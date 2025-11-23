cmake_minimum_required(VERSION 3.20)
project(rayforce VERSION 1.0 LANGUAGES C)

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)

# Options
option(BUILD_SHARED_LIBS "Build shared libraries" OFF)
option(RF_BUILD_WASM "Enable wasm build (emscripten)" OFF)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")
include(CompilerFlags)

# Explicit list of core sources (replaces glob + exclusions). Mirrors Makefile's CORE_OBJECTS
set(CORE_FILES
    aggr.c
    atomic.c
    binary.c
    chrono.c
    cmp.c
    compose.c
    cond.c
    date.c
    dynlib.c
    env.c
    error.c
    eval.c
    fdmap.c
    filter.c
    format.c
    freelist.c
    fs.c
    group.c
    guid.c
    hash.c
    heap.c
    index.c
    io.c
    ipc.c
    items.c
    iter.c
    join.c
    lambda.c
    log.c
    logic.c
    math.c
    misc.c
    mmap.c
    nfo.c
    ops.c
    order.c
    os.c
    parse.c
    poll.c
    pool.c
    proc.c
    progress.c
    query.c
    rayforce.c
    repl.c
    runtime.c
    serde.c
    signal.c
    sock.c
    sort.c
    string.c
    symbols.c
    sys.c
    temporal.c
    term.c
    thread.c
    time.c
    timestamp.c
    unary.c
    update.c
    util.c
    vary.c
)

set(CORE_SRCS "")
foreach(f ${CORE_FILES})
    list(APPEND CORE_SRCS "${CMAKE_SOURCE_DIR}/core/${f}")
endforeach()

add_library(rayforce-lib ${CORE_SRCS})
add_force_include(rayforce-lib "${CMAKE_SOURCE_DIR}/core/def.h")

# Platform specific compile definitions (moved into CompilerFlags.cmake)
apply_compiler_flags(rayforce-lib)

# Build the CLI app
add_executable(rayforce app/main.c)
target_link_libraries(rayforce PRIVATE m dl pthread)
target_include_directories(rayforce PRIVATE ${CMAKE_SOURCE_DIR}/core)
target_link_libraries(rayforce PRIVATE rayforce-lib)
if (UNIX AND NOT APPLE)
    target_link_libraries(rayforce PRIVATE rt)
endif()

apply_compiler_flags(rayforce)
add_force_include(rayforce "${CMAKE_SOURCE_DIR}/core/def.h")

# Tests
option(STOP_ON_FAIL "Stop tests on first failure" OFF)
add_executable(rayforce-test tests/main.c)
target_link_libraries(rayforce-test PRIVATE m dl pthread)
if(STOP_ON_FAIL)
    target_compile_definitions(rayforce-test PRIVATE STOP_ON_FAIL=1)
endif()
target_link_libraries(rayforce-test PRIVATE rayforce-lib)
if (UNIX AND NOT APPLE)
    target_link_libraries(rayforce-test PRIVATE rt)
endif()
add_test(NAME rayforce-test COMMAND rayforce-test)
apply_compiler_flags(rayforce-test)
add_force_include(rayforce-test "${CMAKE_SOURCE_DIR}/core/def.h")

# Coverage target (generates HTML coverage report using lcov)
if(CMAKE_BUILD_TYPE STREQUAL "Debug" AND CMAKE_C_FLAGS MATCHES "--coverage")
    find_program(LCOV_PATH lcov)
    find_program(GENHTML_PATH genhtml)
    
    if(LCOV_PATH AND GENHTML_PATH)
        add_custom_target(coverage
            COMMAND ${LCOV_PATH} --directory . --zerocounters
            COMMAND $<TARGET_FILE:rayforce-test>
            COMMAND ${LCOV_PATH} --capture --directory . --output-file coverage.info --ignore-errors unused
            COMMAND ${LCOV_PATH} --remove coverage.info '/usr/*' '${CMAKE_SOURCE_DIR}/tests/*' --output-file coverage.info --ignore-errors unused
            COMMAND ${LCOV_PATH} --list coverage.info
            COMMAND ${GENHTML_PATH} coverage.info --output-directory coverage_report
            COMMAND ${CMAKE_COMMAND} -E echo "Coverage report generated in coverage_report/index.html"
            WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
            DEPENDS rayforce-test
            COMMENT "Generating code coverage report..."
        )
    else()
        message(STATUS "lcov and/or genhtml not found - coverage target not available")
    endif()
endif()

# Bench
add_executable(rayforce-bench bench/main.c)
target_link_libraries(rayforce-bench PRIVATE m dl pthread)
target_link_libraries(rayforce-bench PRIVATE rayforce-lib)
if (UNIX AND NOT APPLE)
    target_link_libraries(rayforce-bench PRIVATE rt)
endif()
apply_compiler_flags(rayforce-bench)
add_force_include(rayforce-bench "${CMAKE_SOURCE_DIR}/core/def.h")

# Expose an install target for the library and app
install(TARGETS rayforce-lib rayforce 
        RUNTIME DESTINATION bin
        LIBRARY DESTINATION lib
        ARCHIVE DESTINATION lib)

if (CMAKE_SYSTEM_NAME STREQUAL "Emscripten")
    message(STATUS "Configuring for Emscripten: creating wasm target")
    add_executable(rayforce-wasm app/main.c)
    target_include_directories(rayforce-wasm PRIVATE ${CMAKE_SOURCE_DIR}/core)
    target_link_libraries(rayforce-wasm PRIVATE rayforce-lib)
    # Export a minimal set of symbols similar to the make wasm target in the old build
    target_link_options(rayforce-wasm PRIVATE "-s EXPORTED_FUNCTIONS=['_main','_version','_null','_drop_obj','_clone_obj','_eval_str','_obj_fmt','_strof_obj']" "-s EXPORTED_RUNTIME_METHODS=['ccall','cwrap','FS']" "-s ALLOW_MEMORY_GROWTH=1")
    install(TARGETS rayforce-wasm RUNTIME DESTINATION bin)
endif()

# Add subdirectories for extensions
add_subdirectory(ext/example EXCLUDE_FROM_ALL)
add_subdirectory(ext/raykx EXCLUDE_FROM_ALL)
