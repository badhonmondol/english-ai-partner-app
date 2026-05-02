#include <jni.h>
#include <android/log.h>

#include <algorithm>
#include <cstdint>
#include <sstream>
#include <string>
#include <vector>

#include "llama.h"

#define LOG_TAG "LLMBridge"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)
#define LOGD(...) __android_log_print(ANDROID_LOG_DEBUG, LOG_TAG, __VA_ARGS__)

static llama_model * g_model = nullptr;
static llama_context * g_ctx = nullptr;
static const llama_vocab * g_vocab = nullptr;
static bool g_loaded = false;

struct Message {
    std::string role;
    std::string content;
};

static void appendUtf8(std::string & out, uint32_t cp) {
    if (cp <= 0x7F) {
        out.push_back(static_cast<char>(cp));
    } else if (cp <= 0x7FF) {
        out.push_back(static_cast<char>(0xC0 | (cp >> 6)));
        out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
    } else if (cp <= 0xFFFF) {
        out.push_back(static_cast<char>(0xE0 | (cp >> 12)));
        out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
        out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
    } else {
        out.push_back(static_cast<char>(0xF0 | (cp >> 18)));
        out.push_back(static_cast<char>(0x80 | ((cp >> 12) & 0x3F)));
        out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
        out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
    }
}

static int hexValue(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return 10 + (c - 'a');
    if (c >= 'A' && c <= 'F') return 10 + (c - 'A');
    return -1;
}

static bool extractJsonString(const std::string & obj, const char * key, std::string & out) {
    const std::string needle = std::string("\"") + key + "\"";
    size_t keyPos = obj.find(needle);
    if (keyPos == std::string::npos) return false;

    size_t colon = obj.find(':', keyPos + needle.size());
    if (colon == std::string::npos) return false;

    size_t pos = obj.find('"', colon + 1);
    if (pos == std::string::npos) return false;
    pos++;

    out.clear();
    while (pos < obj.size()) {
        const char c = obj[pos++];
        if (c == '"') return true;
        if (c != '\\' || pos >= obj.size()) {
            out.push_back(c);
            continue;
        }

        const char esc = obj[pos++];
        switch (esc) {
            case '"': out.push_back('"'); break;
            case '\\': out.push_back('\\'); break;
            case '/': out.push_back('/'); break;
            case 'b': out.push_back('\b'); break;
            case 'f': out.push_back('\f'); break;
            case 'n': out.push_back('\n'); break;
            case 'r': out.push_back('\r'); break;
            case 't': out.push_back('\t'); break;
            case 'u': {
                if (pos + 4 > obj.size()) return false;
                uint32_t cp = 0;
                for (int i = 0; i < 4; i++) {
                    const int v = hexValue(obj[pos++]);
                    if (v < 0) return false;
                    cp = (cp << 4) | static_cast<uint32_t>(v);
                }
                appendUtf8(out, cp);
                break;
            }
            default:
                out.push_back(esc);
                break;
        }
    }

    return false;
}

static std::vector<Message> parseMessages(const std::string & json) {
    std::vector<Message> messages;
    size_t pos = 0;

    while ((pos = json.find('{', pos)) != std::string::npos) {
        bool inString = false;
        bool escape = false;
        size_t end = std::string::npos;

        for (size_t i = pos + 1; i < json.size(); i++) {
            const char c = json[i];
            if (escape) {
                escape = false;
                continue;
            }
            if (c == '\\') {
                escape = true;
                continue;
            }
            if (c == '"') {
                inString = !inString;
                continue;
            }
            if (!inString && c == '}') {
                end = i;
                break;
            }
        }

        if (end == std::string::npos) break;

        const std::string obj = json.substr(pos, end - pos + 1);
        Message msg;
        if (extractJsonString(obj, "role", msg.role) &&
            extractJsonString(obj, "content", msg.content) &&
            !msg.role.empty() &&
            !msg.content.empty()) {
            messages.push_back(msg);
        }

        pos = end + 1;
    }

    return messages;
}

static std::string buildPrompt(const std::vector<Message> & messages) {
    std::vector<llama_chat_message> chat;
    chat.reserve(messages.size());

    for (const auto & msg : messages) {
        chat.push_back({msg.role.c_str(), msg.content.c_str()});
    }

    if (!chat.empty()) {
        int32_t required = llama_chat_apply_template(
                "llama4",
                chat.data(),
                chat.size(),
                true,
                nullptr,
                0);
        if (required > 0) {
            std::string prompt(static_cast<size_t>(required) + 1, '\0');
            const int32_t written = llama_chat_apply_template(
                    "llama4",
                    chat.data(),
                    chat.size(),
                    true,
                    prompt.data(),
                    required + 1);
            if (written > 0) {
                prompt.resize(static_cast<size_t>(written));
                return prompt;
            }
        }
    }

    std::ostringstream prompt;
    for (const auto & msg : messages) {
        if (msg.role == "system") {
            prompt << "<|header_start|>system<|header_end|>\n\n"
                   << msg.content << "<|eot|>";
        } else if (msg.role == "user") {
            prompt << "<|header_start|>user<|header_end|>\n\n"
                   << msg.content << "<|eot|>";
        } else if (msg.role == "assistant") {
            prompt << "<|header_start|>assistant<|header_end|>\n\n"
                   << msg.content << "<|eot|>";
        }
    }

    prompt << "<|header_start|>assistant<|header_end|>\n\n";
    return prompt.str();
}

static std::vector<llama_token> tokenizePrompt(const std::string & prompt) {
    std::vector<llama_token> tokens(prompt.size() + 32);
    int32_t n = llama_tokenize(
            g_vocab,
            prompt.c_str(),
            static_cast<int32_t>(prompt.size()),
            tokens.data(),
            static_cast<int32_t>(tokens.size()),
            true,
            true);

    if (n < 0) {
        tokens.resize(static_cast<size_t>(-n));
        n = llama_tokenize(
                g_vocab,
                prompt.c_str(),
                static_cast<int32_t>(prompt.size()),
                tokens.data(),
                static_cast<int32_t>(tokens.size()),
                true,
                true);
    }

    if (n <= 0) return {};
    tokens.resize(static_cast<size_t>(n));
    return tokens;
}

static bool decodeTokens(const std::vector<llama_token> & tokens) {
    const int32_t nBatch = std::max<int32_t>(1, static_cast<int32_t>(llama_n_batch(g_ctx)));

    for (int32_t i = 0; i < static_cast<int32_t>(tokens.size()); i += nBatch) {
        const int32_t n = std::min<int32_t>(nBatch, static_cast<int32_t>(tokens.size()) - i);
        llama_batch batch = llama_batch_get_one(const_cast<llama_token *>(tokens.data() + i), n);
        const int32_t decoded = llama_decode(g_ctx, batch);
        if (decoded != 0) {
            LOGE("llama_decode failed for prompt chunk: %d", decoded);
            return false;
        }
    }

    return true;
}

static void trim(std::string & text) {
    while (!text.empty() && (text.front() == ' ' || text.front() == '\n' || text.front() == '\r' || text.front() == '\t')) {
        text.erase(text.begin());
    }
    while (!text.empty() && (text.back() == ' ' || text.back() == '\n' || text.back() == '\r' || text.back() == '\t')) {
        text.pop_back();
    }
}

extern "C"
JNIEXPORT jboolean JNICALL
Java_com_englishpartner_app_MainActivity_nativeLoadModel(
        JNIEnv * env, jobject /* thiz */, jstring modelPathJ) {
    const char * modelPath = env->GetStringUTFChars(modelPathJ, nullptr);
    LOGI("Loading model from: %s", modelPath);

    if (g_ctx) {
        llama_free(g_ctx);
        g_ctx = nullptr;
    }
    if (g_model) {
        llama_model_free(g_model);
        g_model = nullptr;
    }
    g_vocab = nullptr;
    g_loaded = false;

    llama_model_params mparams = llama_model_default_params();
    mparams.n_gpu_layers = 0;

    g_model = llama_model_load_from_file(modelPath, mparams);
    env->ReleaseStringUTFChars(modelPathJ, modelPath);

    if (!g_model) {
        LOGE("Failed to load model");
        return JNI_FALSE;
    }

    g_vocab = llama_model_get_vocab(g_model);
    if (!g_vocab) {
        LOGE("Failed to get model vocab");
        llama_model_free(g_model);
        g_model = nullptr;
        return JNI_FALSE;
    }

    llama_context_params cparams = llama_context_default_params();
    cparams.n_ctx = 4096;
    cparams.n_batch = 512;
    cparams.n_ubatch = 256;
    cparams.n_seq_max = 1;
    cparams.n_threads = 4;
    cparams.n_threads_batch = 4;

    g_ctx = llama_init_from_model(g_model, cparams);
    if (!g_ctx) {
        LOGE("Failed to create context");
        llama_model_free(g_model);
        g_model = nullptr;
        g_vocab = nullptr;
        return JNI_FALSE;
    }

    g_loaded = true;
    LOGI("Model loaded successfully");
    return JNI_TRUE;
}

extern "C"
JNIEXPORT jstring JNICALL
Java_com_englishpartner_app_MainActivity_nativeGenerate(
        JNIEnv * env, jobject /* thiz */,
        jstring messagesJsonJ,
        jint maxTokens,
        jfloat temperature,
        jfloat topP) {
    if (!g_loaded || !g_model || !g_ctx || !g_vocab) {
        return env->NewStringUTF("Model not loaded. Please wait.");
    }

    const char * messagesJson = env->GetStringUTFChars(messagesJsonJ, nullptr);
    const std::string json(messagesJson);
    env->ReleaseStringUTFChars(messagesJsonJ, messagesJson);

    const std::vector<Message> messages = parseMessages(json);
    const std::string prompt = buildPrompt(messages);
    LOGD("Prompt length: %zu chars", prompt.size());

    std::vector<llama_token> tokens = tokenizePrompt(prompt);
    if (tokens.empty()) {
        LOGE("Tokenization failed");
        return env->NewStringUTF("Tokenization failed.");
    }

    if (tokens.size() >= llama_n_ctx(g_ctx)) {
        LOGE("Prompt too long: %zu tokens", tokens.size());
        return env->NewStringUTF("Prompt is too long for the local model context.");
    }

    llama_memory_clear(llama_get_memory(g_ctx), true);
    if (!decodeTokens(tokens)) {
        return env->NewStringUTF("Model prompt decode failed.");
    }

    llama_sampler * sampler = llama_sampler_chain_init(llama_sampler_chain_default_params());
    llama_sampler_chain_add(sampler, llama_sampler_init_top_k(40));
    llama_sampler_chain_add(sampler, llama_sampler_init_top_p(topP, 1));
    llama_sampler_chain_add(sampler, llama_sampler_init_temp(std::max(0.01f, temperature)));
    llama_sampler_chain_add(sampler, llama_sampler_init_dist(LLAMA_DEFAULT_SEED));

    std::string result;
    const std::vector<std::string> stopTokens = {
        "<|eot_id|>",
        "<|eot|>",
        "<|end_of_text|>",
        "<|im_end|>",
    };
    int generated = 0;

    while (generated < maxTokens) {
        llama_token token = llama_sampler_sample(sampler, g_ctx, -1);
        llama_sampler_accept(sampler, token);

        if (llama_vocab_is_eog(g_vocab, token)) break;

        char piece[256] = {};
        const int32_t nChars = llama_token_to_piece(
                g_vocab,
                token,
                piece,
                static_cast<int32_t>(sizeof(piece) - 1),
                0,
                false);
        if (nChars > 0) {
            piece[nChars] = '\0';
            result.append(piece, static_cast<size_t>(nChars));
            for (const auto & stopToken : stopTokens) {
                const size_t stopPos = result.find(stopToken);
                if (stopPos != std::string::npos) {
                    result = result.substr(0, stopPos);
                    generated = maxTokens;
                    break;
                }
            }
        }

        llama_batch batch = llama_batch_get_one(&token, 1);
        const int32_t decoded = llama_decode(g_ctx, batch);
        if (decoded != 0) {
            LOGE("llama_decode failed during generation: %d", decoded);
            break;
        }

        generated++;
    }

    llama_sampler_free(sampler);
    trim(result);

    LOGI("Generated %d tokens", generated);
    if (result.empty()) {
        result = "The local model returned an empty response. Try again.";
    }

    return env->NewStringUTF(result.c_str());
}

extern "C"
JNIEXPORT void JNICALL
Java_com_englishpartner_app_MainActivity_nativeUnloadModel(
        JNIEnv * /* env */, jobject /* thiz */) {
    LOGI("Unloading model...");
    if (g_ctx) {
        llama_free(g_ctx);
        g_ctx = nullptr;
    }
    if (g_model) {
        llama_model_free(g_model);
        g_model = nullptr;
    }
    g_vocab = nullptr;
    g_loaded = false;
}

extern "C"
JNIEXPORT jboolean JNICALL
Java_com_englishpartner_app_MainActivity_nativeIsModelLoaded(
        JNIEnv * /* env */, jobject /* thiz */) {
    return g_loaded ? JNI_TRUE : JNI_FALSE;
}

extern "C" {
    void llama_log_callback_default(ggml_log_level level, const char * text, void * /*user_data*/) {
        if (level == GGML_LOG_LEVEL_ERROR) {
            LOGE("%s", text);
        } else {
            LOGD("%s", text);
        }
    }
}

JNIEXPORT jint JNI_OnLoad(JavaVM * /*vm*/, void * /*reserved*/) {
    llama_log_set(llama_log_callback_default, nullptr);
    llama_backend_init();
    LOGI("llama backend initialized");
    return JNI_VERSION_1_6;
}

JNIEXPORT void JNI_OnUnload(JavaVM * /*vm*/, void * /*reserved*/) {
    if (g_ctx) {
        llama_free(g_ctx);
        g_ctx = nullptr;
    }
    if (g_model) {
        llama_model_free(g_model);
        g_model = nullptr;
    }
    g_vocab = nullptr;
    g_loaded = false;
    llama_backend_free();
    LOGI("llama backend freed");
}
