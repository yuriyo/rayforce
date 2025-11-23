project(ext-raykx NONE)
cmake_minimum_required(VERSION 3.20)

set(RAYKX_SRCS raykx.c serde.c types.c)
add_library(raykx SHARED ${RAYKX_SRCS})
# Use -iquote so "header.h" finds core headers but <header.h> finds system headers
# This prevents core/string.h from shadowing system <string.h>
target_compile_options(raykx PRIVATE 
    -iquote ${CMAKE_SOURCE_DIR}/core
    -fPIC -Wall -Wextra -std=c17 -O3 -fsigned-char 
    -march=native -fassociative-math -ftree-vectorize -funsafe-math-optimizations 
    -funroll-loops -ffast-math -m64 -flax-vector-conversions -fno-math-errno)
target_link_libraries(raykx PRIVATE m dl pthread)

# Allow undefined symbols (they'll be resolved at runtime by the loading executable)
if(APPLE)
    target_link_options(raykx PRIVATE -undefined dynamic_lookup)
elseif(UNIX)
    target_link_options(raykx PRIVATE -Wl,--allow-shlib-undefined)
endif()

install(TARGETS raykx LIBRARY DESTINATION lib)
