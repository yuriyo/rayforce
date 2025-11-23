# RayforceDB

![RayforceDB Cover](docs/assets/images/cover.png)

[![Tests](https://img.shields.io/badge/Tests-passing-success?logo=github&style=flat)](https://singaraiona.github.io/rayforce/tests_report/) [![Coverage](https://img.shields.io/badge/Coverage-passing-brightgreen?style=flat&logo=github)](https://singaraiona.github.io/rayforce/coverage_report/) [![Release](https://img.shields.io/badge/Release-latest-blue?logo=github&style=flat)](https://github.com/singaraiona/rayforce/releases) [![Documentation](https://img.shields.io/badge/Documentation-latest-blue?logo=github&style=flat)](https://singaraiona.github.io/rayforce/)

A high-performance columnar vector database written in pure C. RayforceDB combines the power of columnar storage with SIMD vectorization to deliver fast analytics on time-series and big data workloads.

## Features

- **Columnar storage** with vectorized operations for analytical workloads
- **Minimal footprint**: <1Mb binary, zero dependencies
- **Cross-platform**: Linux, macOS, Windows, WebAssembly
- **Simple query language**: Lisp-like Rayfall syntax, no complex SQL
- **Custom memory management**: Parallel lockfree buddy allocator optimized for analytical workloads

## Quick Start

```bash
git clone https://github.com/singaraiona/rayforce.git
cd rayforce
cmake --preset release
cmake --build --preset build-release
./build/release/rayforce
```

## Use Cases

- Financial analytics and high-frequency trading data
- IoT sensor data and time-series monitoring
- Real-time analytics and streaming data
- Embedded systems and edge computing
- Data science and exploratory analysis
- LLMs and semantic retrieval

## Building

```bash
# Primary build system: CMake
cmake --preset debug         # Configure Debug build
cmake --build build/debug    # Build Debug

cmake --preset release       # Configure Release build
cmake --build build/release  # Build Release

cmake --build build/debug --target rayforce-test   # Run tests via binary
ctest --test-dir build/debug                          # Run tests using CTest

cmake --build build/release --target rayforce-bench  # Build benchmark target
```

Note: This repository no longer supports Makefile-based builds. The recommended and supported build system is CMake; please use the provided `CMakePresets.json`.

## Build Toolset Presets

You can build the project with different toolsets using presets (selects from `CMakePresets.json`):

```bash
# Build using GCC toolset
cmake --preset gcc
cmake --build --preset build-gcc

# Build using Clang toolset
cmake --preset clang
cmake --build --preset build-clang

# Build using MSVC (Windows Visual Studio generator)
cmake --preset msvc
cmake --build --preset build-msvc --config Release
```

## WebAssembly (Emscripten)

To build WebAssembly using Emscripten, first install the EMSDK and set the EMSCRIPTEN_ROOT environment variable so CMake can find the toolchain file. Example commands:

```bash
git clone https://github.com/emscripten-core/emsdk.git
cd emsdk
./emsdk install latest
./emsdk activate latest
source ./emsdk_env.sh
export EMSCRIPTEN_ROOT="$EMSDK"
cd ../rayforce
cmake --preset emscripten
cmake --build build/emscripten --config Release
```



## Documentation

- [Full Documentation](https://singaraiona.github.io/rayforce/)
- [Test Reports](https://singaraiona.github.io/rayforce/tests_report/)
- [Coverage Reports](https://singaraiona.github.io/rayforce/coverage_report/)

## Contributing

Contributions are welcome! You can help by:

- Reporting bugs and requesting features via [GitHub Issues](https://github.com/singaraiona/rayforce/issues)
- Submitting pull requests
- Creating example scripts and use cases
- Improving documentation

## Development Partnership

RayforceDB is jointly developed with and sponsored by **[Lynx](https://www.lynxtrading.com/)**.

This partnership has been instrumental in making RayforceDB a mature, production-ready database system. Lynx Capital's active involvement in development and their commitment to innovative open-source technologies in the financial sector has enabled RayforceDB to reach its full potential.
