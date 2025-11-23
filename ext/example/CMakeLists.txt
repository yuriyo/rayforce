project(ext-example NONE)
cmake_minimum_required(VERSION 3.20)

add_library(example SHARED example.c)
# Use -iquote so "header.h" finds core headers but <header.h> finds system headers
target_compile_options(example PRIVATE 
    -iquote ${CMAKE_SOURCE_DIR}/core
    -fPIC -Wall -Wextra -std=c17 -Ofast -march=native 
    -fassociative-math -ftree-vectorize -fno-math-errno -funsafe-math-optimizations 
    -ffinite-math-only -funroll-loops -m64)

# Allow undefined symbols (they'll be resolved at runtime by the loading executable)
if(APPLE)
    target_link_options(example PRIVATE -undefined dynamic_lookup)
elseif(UNIX)
    target_link_options(example PRIVATE -Wl,--allow-shlib-undefined)
endif()

install(TARGETS example LIBRARY DESTINATION lib)
