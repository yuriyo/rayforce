if(NOT DEFINED EMSCRIPTEN_ROOT)
  message(FATAL_ERROR "EMSCRIPTEN_ROOT must be defined when using this toolchain file (set EMSCRIPTEN_ROOT env var pointing to Emscripten SDK)")
endif()

set(CMAKE_SYSTEM_NAME "Emscripten")
set(CMAKE_C_COMPILER "${EMSCRIPTEN_ROOT}/upstream/emscripten/emcc")
set(CMAKE_CXX_COMPILER "${EMSCRIPTEN_ROOT}/upstream/emscripten/em++")
set(CMAKE_AR "${EMSCRIPTEN_ROOT}/upstream/emscripten/emar")
set(CMAKE_RANLIB "${EMSCRIPTEN_ROOT}/upstream/emscripten/emranlib")

# Minimal linker flags for Emscripten
set(CMAKE_EXE_LINKER_FLAGS "-s WASM=1 -s ALLOW_MEMORY_GROWTH=1" CACHE STRING "Emscripten linker flags" FORCE)
