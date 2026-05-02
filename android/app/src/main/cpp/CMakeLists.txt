cmake_minimum_required(VERSION 3.22.1)
project("llm_bridge" CXX C)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_C_STANDARD 11)

# ─── Optimization flags ───────────────────────────────────────────────────────
# ggml uses NaN/Inf checks internally, so do not enable -ffast-math.
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -O3 -fno-finite-math-only")
set(CMAKE_C_FLAGS   "${CMAKE_C_FLAGS}   -O3 -fno-finite-math-only")

# ARM NEON SIMD (speeds up inference on Android ARM64)
if(ANDROID_ABI STREQUAL "arm64-v8a")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -march=armv8-a+simd")
    set(CMAKE_C_FLAGS   "${CMAKE_C_FLAGS}   -march=armv8-a+simd")
    add_definitions(-DGGML_USE_NEON)
endif()

# ─── llama.cpp source directory ──────────────────────────────────────────────
# Place the llama.cpp repo inside: android/app/src/main/cpp/llama.cpp/
set(LLAMA_DIR ${CMAKE_CURRENT_SOURCE_DIR}/llama.cpp)

# llama.cpp build options
set(LLAMA_BUILD_TESTS    OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_SERVER   OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_TOOLS    OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_COMMON   OFF CACHE BOOL "" FORCE)
set(BUILD_SHARED_LIBS    OFF CACHE BOOL "" FORCE)
set(GGML_OPENMP          OFF CACHE BOOL "" FORCE)
set(GGML_LLAMAFILE       OFF CACHE BOOL "" FORCE)

# Add llama.cpp as a subdirectory
add_subdirectory(${LLAMA_DIR} llama_build)

# ─── Our JNI bridge library ───────────────────────────────────────────────────
add_library(
    llm_bridge
    SHARED
    llm_bridge.cpp
)

# Include pathsL
target_include_directories(llm_bridge PRIVATE
    ${LLAMA_DIR}/include
    ${LLAMA_DIR}/ggml/include
)

# Link libraries
target_link_libraries(llm_bridge
    llama
    android
    log
    ${CMAKE_DL_LIBS}
)

# Strip debug symbols in release
if(CMAKE_BUILD_TYPE STREQUAL "Release")
    target_compile_options(llm_bridge PRIVATE -g0 -Os)
endif()
