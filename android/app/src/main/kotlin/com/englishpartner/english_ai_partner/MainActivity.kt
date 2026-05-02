package com.englishpartner.app

import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.*
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

class MainActivity : FlutterActivity() {

    companion object {
        private const val TAG = "EnglishPartner"
        private const val CHANNEL = "com.englishpartner.app/llm"
        private var nativeLibraryLoaded = false

        // Load the native C++ library
        init {
            try {
                System.loadLibrary("llm_bridge")
                nativeLibraryLoaded = true
                Log.d(TAG, "Native library loaded successfully")
            } catch (e: Throwable) {
                nativeLibraryLoaded = false
                Log.e(TAG, "Failed to load native library: ${e.message}")
            }
        }
    }

    // Native method declarations
    private external fun nativeLoadModel(modelPath: String): Boolean
    private external fun nativeGenerate(
        messagesJson: String,
        maxTokens: Int,
        temperature: Float,
        topP: Float
    ): String
    private external fun nativeUnloadModel()
    private external fun nativeIsModelLoaded(): Boolean

    private var methodChannel: MethodChannel? = null
    private val scope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    private var isModelLoaded = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        methodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        )

        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "loadBundledModel" -> {
                    if (!nativeLibraryLoaded) {
                        result.error(
                            "NATIVE_ENGINE_MISSING",
                            "llama.cpp native engine is missing. Add android/app/src/main/cpp/llama.cpp and rebuild.",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    val assetPath = call.argument<String>("assetPath") ?: ""
                    val fileName = call.argument<String>("fileName") ?: "model.gguf"
                    if (assetPath.isEmpty()) {
                        result.error("INVALID_ASSET", "Model asset path is empty", null)
                        return@setMethodCallHandler
                    }

                    scope.launch {
                        try {
                            val modelPath = copyBundledModel(assetPath, fileName)
                            Log.d(TAG, "Loading bundled model from: $modelPath")
                            val success = nativeLoadModel(modelPath)
                            isModelLoaded = success

                            withContext(Dispatchers.Main) {
                                result.success(success)
                            }
                        } catch (e: Throwable) {
                            Log.e(TAG, "Error loading bundled model: ${e.message}")
                            withContext(Dispatchers.Main) {
                                result.error("LOAD_BUNDLED_ERROR", e.message, null)
                            }
                        }
                    }
                }

                "loadModel" -> {
                    if (!nativeLibraryLoaded) {
                        result.error(
                            "NATIVE_ENGINE_MISSING",
                            "llama.cpp native engine is missing. Add android/app/src/main/cpp/llama.cpp and rebuild.",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    val modelPath = call.argument<String>("modelPath") ?: ""
                    if (modelPath.isEmpty()) {
                        result.error("INVALID_PATH", "Model path is empty", null)
                        return@setMethodCallHandler
                    }

                    scope.launch {
                        try {
                            Log.d(TAG, "Loading model from: $modelPath")
                            val success = nativeLoadModel(modelPath)
                            isModelLoaded = success
                            Log.d(TAG, "Model loaded: $success")

                            withContext(Dispatchers.Main) {
                                result.success(success)
                            }
                        } catch (e: Throwable) {
                            Log.e(TAG, "Error loading model: ${e.message}")
                            withContext(Dispatchers.Main) {
                                result.error("LOAD_ERROR", e.message, null)
                            }
                        }
                    }
                }

                "generate" -> {
                    if (!nativeLibraryLoaded) {
                        result.error(
                            "NATIVE_ENGINE_MISSING",
                            "llama.cpp native engine is missing. Add android/app/src/main/cpp/llama.cpp and rebuild.",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    if (!isModelLoaded) {
                        result.error("MODEL_NOT_LOADED", "Model is not loaded yet", null)
                        return@setMethodCallHandler
                    }

                    val messages = call.argument<List<Map<String, String>>>("messages")
                        ?: emptyList()
                    val maxTokens = call.argument<Int>("maxTokens") ?: 256
                    val temperature = (call.argument<Double>("temperature") ?: 0.8).toFloat()
                    val topP = (call.argument<Double>("topP") ?: 0.9).toFloat()

                    // Convert messages to JSON string for C++
                    val messagesJson = buildMessagesJson(messages)

                    scope.launch {
                        try {
                            Log.d(TAG, "Generating response...")
                            val response = nativeGenerate(
                                messagesJson,
                                maxTokens,
                                temperature,
                                topP
                            )
                            Log.d(TAG, "Response generated: ${response.take(50)}...")

                            withContext(Dispatchers.Main) {
                                result.success(response.trim())
                            }
                        } catch (e: Throwable) {
                            Log.e(TAG, "Error generating: ${e.message}")
                            withContext(Dispatchers.Main) {
                                result.error("GENERATE_ERROR", e.message, null)
                            }
                        }
                    }
                }

                "unloadModel" -> {
                    scope.launch {
                        try {
                            if (nativeLibraryLoaded) {
                                nativeUnloadModel()
                            }
                            isModelLoaded = false
                            withContext(Dispatchers.Main) {
                                result.success(true)
                            }
                        } catch (e: Throwable) {
                            withContext(Dispatchers.Main) {
                                result.error("UNLOAD_ERROR", e.message, null)
                            }
                        }
                    }
                }

                "isModelLoaded" -> {
                    result.success(isModelLoaded)
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun copyBundledModel(assetPath: String, fileName: String): String {
        val target = File(filesDir, fileName)
        if (target.exists() && target.length() > 0L) {
            return target.absolutePath
        }

        target.parentFile?.mkdirs()
        assets.open(assetPath).use { input ->
            target.outputStream().use { output ->
                input.copyTo(output, bufferSize = 1024 * 1024)
            }
        }

        return target.absolutePath
    }

    private fun buildMessagesJson(messages: List<Map<String, String>>): String {
        val jsonArray = JSONArray()
        for (msg in messages) {
            val obj = JSONObject()
            obj.put("role", msg["role"] ?: "user")
            obj.put("content", msg["content"] ?: "")
            jsonArray.put(obj)
        }
        return jsonArray.toString()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
    }

    override fun onDestroy() {
        scope.cancel()
        if (nativeLibraryLoaded && isModelLoaded) {
            try {
                nativeUnloadModel()
            } catch (e: Throwable) {
                Log.e(TAG, "Error unloading model on destroy: ${e.message}")
            }
        }
        super.onDestroy()
    }
}
