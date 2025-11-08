# Bazel Rules for Green Hills Embedded C/C++

This repository provides Bazel build rules for building C/C++ embedded system projects using the Green Hills MULTI toolchain.

## Overview

Green Hills MULTI is a comprehensive development platform for embedded systems. These Bazel rules allow you to:

- Build embedded C/C++ projects with the Green Hills toolchain
- Support multiple architectures (ARM, ARM64, PowerPC, etc.)
- Create static libraries and embedded binaries
- Generate multiple output formats (ELF, HEX, BIN, SREC)
- Manage linker scripts and memory maps
- Cross-compile for various embedded targets

## Prerequisites

- Bazel 7.0.0 or later
- Green Hills MULTI toolchain installed
- Set `GHS_TOOLCHAIN_PATH` environment variable to your Green Hills installation directory

## Installation

### Using Bzlmod (recommended for Bazel 6.0+)

Add to your `MODULE.bazel`:

```python
bazel_dep(name = "rules_greenhills_embedded", version = "1.0.0")
```

### Using WORKSPACE

Add to your `WORKSPACE` file:

```python
load("@bazel_tools//tools/build_defs/repo:git.bzl", "git_repository")

git_repository(
    name = "rules_greenhills_embedded",
    remote = "https://github.com/yourusername/rules_greenhills_embedded.git",
    tag = "v1.0.0",
)
```

## Quick Start

### 1. Create a Simple Embedded Binary

```python
# BUILD.bazel
load("@rules_greenhills_embedded//:defs.bzl", "gh_embedded_binary")

gh_embedded_binary(
    name = "hello_world",
    srcs = ["main.c"],
    copts = [
        "-cpu=cortexm4",
        "-thumb",
    ],
    defines = [
        "TARGET_CORTEX_M4",
    ],
    linkopts = [
        "-nostdlib",
    ],
    entry_point = "Reset_Handler",
)
```

### 2. Build Your Project

```bash
# Build for ARM Cortex-M4
bazel build //your/project:hello_world --platforms=@rules_greenhills_embedded//platforms:cortex_m4

# Build for PowerPC
bazel build //your/project:hello_world --platforms=@rules_greenhills_embedded//platforms:powerpc_e200

# Build for ARM64
bazel build //your/project:hello_world --platforms=@rules_greenhills_embedded//platforms:cortex_a53
```

## Build Rules

### gh_embedded_library

Creates a static library for embedded targets.

```python
gh_embedded_library(
    name = "math_utils",
    srcs = ["math_utils.c"],
    hdrs = ["math_utils.h"],
    copts = ["-cpu=cortexm4"],
    defines = ["USE_HARDWARE_FPU"],
)
```

**Attributes:**
- `name`: Target name
- `srcs`: List of C/C++ source files
- `hdrs`: List of header files
- `deps`: List of library dependencies
- `includes`: List of include directories
- `copts`: Compiler options
- `defines`: Preprocessor defines
- `linkopts`: Linker options

### gh_embedded_binary

Creates an embedded executable binary.

```python
gh_embedded_binary(
    name = "firmware",
    srcs = ["main.c"],
    deps = [":math_utils"],
    copts = ["-cpu=cortexm4", "-thumb"],
    linkopts = ["-nostdlib"],
    linker_script = "memory.ld",
    entry_point = "Reset_Handler",
    output_format = "hex",
)
```

**Attributes:**
- `name`: Target name
- `srcs`: List of C/C++ source files
- `deps`: List of dependencies
- `copts`: Compiler options
- `defines`: Preprocessor defines
- `linkopts`: Linker options
- `linker_script`: Linker script file (optional)
- `additional_linker_inputs`: Additional files for linking
- `memory_map`: Memory map file (optional)
- `entry_point`: Entry point symbol (default: _start)
- `output_format`: Output format (elf, hex, bin, srec)

## Supported Platforms

### ARM Platforms
- `cortex_m4`: ARM Cortex-M4
- `cortex_m7`: ARM Cortex-M7
- `cortex_a53`: ARM Cortex-A53
- `cortex_a57`: ARM Cortex-A57
- `arm_generic`: Generic ARM

### PowerPC Platforms
- `powerpc_e200`: PowerPC e200
- `powerpc_e500`: PowerPC e500
- `ppc_generic`: Generic PowerPC

### ARM64 Platforms
- `arm64_generic`: Generic ARM64

## Compiler Options

Common Green Hills compiler options:

### CPU Selection
- `-cpu=cortexm4`: ARM Cortex-M4
- `-cpu=cortexm7`: ARM Cortex-M7
- `-cpu=cortexa53`: ARM Cortex-A53
- `-cpu=ppc`: PowerPC

### Code Generation
- `-thumb`: Generate Thumb code (ARM)
- `-big`: Big-endian code generation
- `-little`: Little-endian code generation

### Optimization
- `-O0`: No optimization
- `-O1`: Basic optimization
- `-O2`: Full optimization
- `-O3`: Aggressive optimization
- `-Ospeed`: Optimize for speed
- `-Osize`: Optimize for size

### Debugging
- `-g`: Generate debug information
- `-dual_debug`: Generate both DWARF and Green Hills debug info

### Warnings
- `-Wall`: Enable all warnings
- `-Werror`: Treat warnings as errors

## Advanced Usage

### Using Linker Scripts

```python
gh_embedded_binary(
    name = "firmware",
    srcs = ["main.c"],
    linker_script = "linker.ld",
    additional_linker_inputs = ["linker.ld"],
    linkopts = [
        "-nostdlib",
        "-Wl,--gc-sections",
    ],
)
```

### Multi-Architecture Builds

```python
gh_embedded_binary(
    name = "app",
    srcs = ["main.c"],
    copts = select({
        "//platforms:cortex_m4": ["-cpu=cortexm4", "-thumb"],
        "//platforms:powerpc_e200": ["-cpu=ppc"],
        "//conditions:default": [],
    }),
)
```

### Generating Multiple Output Formats

```bash
# Generate HEX file
bazel build //your/project:firmware_hex

# Generate BIN file
bazel build //your/project:firmware_bin

# Generate SREC file
bazel build //your/project:firmware_srec
```

## Configuration

### Setting Green Hills Toolchain Path

Set the environment variable before building:

```bash
export GHS_TOOLCHAIN_PATH=/opt/greenhills/multi
bazel build //...
```

Or create a `.bazelrc` file:

```
build --action_env=GHS_TOOLCHAIN_PATH=/opt/greenhills/multi
```

### Configuring Toolchain

You can customize the toolchain by modifying `toolchain/cc_toolchain_config.bzl`.

## Examples

See the `examples/` directory for complete working examples:

- `examples/hello_world/`: Simple Hello World application
- `examples/library_example/`: Using libraries in embedded projects
- `examples/multi_arch/`: Multi-architecture support

## Troubleshooting

### Compiler Not Found

Ensure `GHS_TOOLCHAIN_PATH` is set correctly:

```bash
export GHS_TOOLCHAIN_PATH=/path/to/greenhills/multi
```

### Linker Errors

Check that your linker script is correct and all necessary startup files are included.

### Platform Selection

Always specify the target platform when building:

```bash
bazel build //... --platforms=@rules_greenhills_embedded//platforms:cortex_m4
```

## Contributing

Contributions are welcome! Please submit issues and pull requests on GitHub.

## License

This project is licensed under the Apache License 2.0 - see the LICENSE file for details.

## Support

For questions and support:
- Open an issue on GitHub
- Check the Green Hills MULTI documentation
- Review the example projects

## Resources

- [Bazel Documentation](https://bazel.build/)
- [Green Hills MULTI](https://www.ghs.com/products/MULTI_IDE.html)
- [Embedded C Programming](https://www.embedded.com/)
