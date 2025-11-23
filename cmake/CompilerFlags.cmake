# =====================================================================
#  CompilerFlags.cmake
#  Centralized and portable compiler flags for all toolchains
# =====================================================================

# Ensure this file is included only once
include_guard(GLOBAL)

# Option to make -march=native conditional (useful for CI and cross-compilation)
option(RF_USE_MARCH_NATIVE "Enable -march=native for GCC/Clang where supported" OFF)

# Example:
#   apply_compiler_flags(rayforce-lib)
#
function(apply_compiler_flags target)

    # ==============================================================
    # GNU + Clang (Linux, macOS, BSD)
    # ==============================================================
    if (CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")

        target_compile_options(${target} PRIVATE

            # ---------------- DEBUG ----------------
            $<$<CONFIG:Debug>:
                -g
                -O0
                -Wall
                -Wextra
                -Wunused-function
            >

            # --------------- RELEASE ---------------
            $<$<CONFIG:Release>:
                -fPIC
                -Wall -Wextra
                -O3
                -fsigned-char
                -fassociative-math
                -ftree-vectorize
                -funsafe-math-optimizations
                -funroll-loops
                -flax-vector-conversions
                -fno-math-errno
            >
        )
    endif()


    # ==============================================================
    # AppleClang (ARM64/Intel macOS)
    # ==============================================================
    if (CMAKE_C_COMPILER_ID STREQUAL "AppleClang")

        target_compile_options(${target} PRIVATE
            $<$<CONFIG:Release>:
                -O3
                -ffast-math
            >
        )
    endif()


    # ==============================================================
    # MSVC / Clang-cl (Windows)
    # ==============================================================
    if (MSVC)
        target_compile_options(${target} PRIVATE

            # Debug
            $<$<CONFIG:Debug>:
                /Zi
                /Od
                /W3
            >

            # Release
            $<$<CONFIG:Release>:
                /O2          # Speed optimization
                /GL          # Whole program optimization
                /fp:fast     # Fast math
            >
        )
    endif()


    # ==============================================================
    # Shared definitions
    # ==============================================================
    target_compile_definitions(${target} PUBLIC
        $<$<CONFIG:Debug>:DEBUG>
    )

    # Platform specific defines available for UNIX-like builds
    if (UNIX AND NOT APPLE)
        target_compile_definitions(${target} PUBLIC "_POSIX_C_SOURCE=200809L" "_DEFAULT_SOURCE" "_GNU_SOURCE")
    endif()

    # If requested, enable -march=native for release builds only
    if (RF_USE_MARCH_NATIVE)
        target_compile_options(${target} PRIVATE $<$<CONFIG:Release>:-march=native>)
    endif()
endfunction()


# Usage:
#   add_force_include(target <path-to-header>)
#
# Example:
#   add_force_include(rayforce-lib "${CMAKE_SOURCE_DIR}/core/def.h")

function(add_force_include target header_file)
    if (NOT EXISTS "${header_file}")
        message(FATAL_ERROR "Force-include file not found: ${header_file}")
    endif()

    if (CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
        target_compile_options(${target} PRIVATE
            "-include" "${header_file}"
        )
    elseif(MSVC)
        # MSVC uses /FI flag
        target_compile_options(${target} PRIVATE
            "/FI${header_file}"
        )
    else()
        message(WARNING "Force-include not supported for compiler: ${CMAKE_C_COMPILER_ID}")
    endif()
endfunction()
