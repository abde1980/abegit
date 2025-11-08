# API Reference

Complete API documentation for Green Hills Bazel rules.

## Table of Contents

- [gh_embedded_library](#gh_embedded_library)
- [gh_embedded_binary](#gh_embedded_binary)
- [gh_embedded_test](#gh_embedded_test)

## gh_embedded_library

Creates a static library for embedded targets using the Green Hills toolchain.

### Signature

```python
gh_embedded_library(
    name,
    srcs = [],
    hdrs = [],
    deps = [],
    includes = [],
    copts = [],
    defines = [],
    linkopts = [],
    visibility = None,
    **kwargs
)
```

### Attributes

| Attribute | Type | Description | Required |
|-----------|------|-------------|----------|
| `name` | `string` | Unique name for this target | Yes |
| `srcs` | `list of labels` | List of C/C++ source files (.c, .cc, .cpp) | No |
| `hdrs` | `list of labels` | List of header files (.h, .hpp) | No |
| `deps` | `list of labels` | List of other libraries this library depends on | No |
| `includes` | `list of strings` | List of include directories relative to the package | No |
| `copts` | `list of strings` | Compiler options for this library | No |
| `defines` | `list of strings` | Preprocessor defines (without -D prefix) | No |
| `linkopts` | `list of strings` | Linker options when linking against this library | No |
| `visibility` | `list of labels` | Visibility specification | No |

### Example

```python
gh_embedded_library(
    name = "sensor_driver",
    srcs = [
        "sensor.c",
        "i2c_hal.c",
    ],
    hdrs = [
        "sensor.h",
        "i2c_hal.h",
    ],
    includes = ["include"],
    copts = [
        "-cpu=cortexm4",
        "-thumb",
        "-O2",
    ],
    defines = [
        "SENSOR_VERSION=2",
        "USE_HARDWARE_I2C",
    ],
    visibility = ["//visibility:public"],
)
```

## gh_embedded_binary

Creates an embedded executable binary using the Green Hills toolchain.

### Signature

```python
gh_embedded_binary(
    name,
    srcs = [],
    deps = [],
    copts = [],
    defines = [],
    linkopts = [],
    linker_script = None,
    additional_linker_inputs = [],
    memory_map = None,
    entry_point = None,
    output_format = "elf",
    visibility = None,
    **kwargs
)
```

### Attributes

| Attribute | Type | Description | Required |
|-----------|------|-------------|----------|
| `name` | `string` | Unique name for this target | Yes |
| `srcs` | `list of labels` | List of C/C++ source files | No |
| `deps` | `list of labels` | List of libraries to link against | No |
| `copts` | `list of strings` | Compiler options | No |
| `defines` | `list of strings` | Preprocessor defines (without -D prefix) | No |
| `linkopts` | `list of strings` | Linker options | No |
| `linker_script` | `label` | Linker script file | No |
| `additional_linker_inputs` | `list of labels` | Additional files needed for linking | No |
| `memory_map` | `label` | Memory map file | No |
| `entry_point` | `string` | Entry point symbol name (default: _start) | No |
| `output_format` | `string` | Output format: "elf", "hex", "bin", or "srec" | No |
| `visibility` | `list of labels` | Visibility specification | No |

### Example

```python
gh_embedded_binary(
    name = "bootloader",
    srcs = [
        "main.c",
        "startup.c",
    ],
    deps = [
        ":flash_driver",
        ":uart_driver",
    ],
    copts = [
        "-cpu=cortexm4",
        "-thumb",
        "-O2",
        "-g",
    ],
    defines = [
        "BOOTLOADER_VERSION=1_0_0",
        "DEBUG_ENABLED",
    ],
    linkopts = [
        "-nostdlib",
        "-Wl,--gc-sections",
        "-Wl,--print-memory-usage",
    ],
    linker_script = "bootloader.ld",
    additional_linker_inputs = ["bootloader.ld"],
    entry_point = "Reset_Handler",
    output_format = "hex",
)
```

## gh_embedded_test

Creates an embedded unit test.

### Signature

```python
gh_embedded_test(
    name,
    srcs = [],
    deps = [],
    copts = [],
    defines = [],
    linkopts = [],
    size = "small",
    visibility = None,
    **kwargs
)
```

### Attributes

| Attribute | Type | Description | Required |
|-----------|------|-------------|----------|
| `name` | `string` | Unique name for this test | Yes |
| `srcs` | `list of labels` | List of C/C++ test source files | No |
| `deps` | `list of labels` | List of dependencies | No |
| `copts` | `list of strings` | Compiler options | No |
| `defines` | `list of strings` | Preprocessor defines | No |
| `linkopts` | `list of strings` | Linker options | No |
| `size` | `string` | Test size: "small", "medium", "large", "enormous" | No |
| `visibility` | `list of labels` | Visibility specification | No |

### Example

```python
gh_embedded_test(
    name = "math_test",
    srcs = ["math_test.c"],
    deps = [
        ":math_utils",
        "@unity//:unity",  # Example test framework
    ],
    copts = ["-cpu=cortexm4"],
    size = "small",
)
```

## Common Compiler Options

### CPU Selection

```python
copts = ["-cpu=cortexm4"]    # ARM Cortex-M4
copts = ["-cpu=cortexm7"]    # ARM Cortex-M7
copts = ["-cpu=cortexa53"]   # ARM Cortex-A53
copts = ["-cpu=ppc"]         # PowerPC
```

### Code Generation

```python
copts = ["-thumb"]           # Generate Thumb code (ARM)
copts = ["-big"]             # Big-endian
copts = ["-little"]          # Little-endian
```

### Optimization

```python
copts = ["-O0"]              # No optimization
copts = ["-O1"]              # Basic optimization
copts = ["-O2"]              # Full optimization
copts = ["-O3"]              # Aggressive optimization
copts = ["-Ospeed"]          # Optimize for speed
copts = ["-Osize"]           # Optimize for size
```

### Debugging

```python
copts = ["-g"]               # Generate debug info
copts = ["-dual_debug"]      # DWARF + GHS debug info
```

## Common Linker Options

```python
linkopts = ["-nostdlib"]                    # Don't use standard library
linkopts = ["-nostartfiles"]                # Don't use standard startup files
linkopts = ["-Wl,--gc-sections"]           # Remove unused sections
linkopts = ["-Wl,--print-memory-usage"]    # Print memory usage
linkopts = ["-Wl,-Map=output.map"]         # Generate map file
```

## Platform Selection

Build for specific platforms using the `--platforms` flag:

```bash
# ARM Cortex-M4
bazel build //:target --platforms=@rules_greenhills_embedded//platforms:cortex_m4

# PowerPC
bazel build //:target --platforms=@rules_greenhills_embedded//platforms:powerpc_e200

# ARM64
bazel build //:target --platforms=@rules_greenhills_embedded//platforms:cortex_a53
```

## Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `GHS_TOOLCHAIN_PATH` | Path to Green Hills MULTI installation | `/opt/greenhills/multi` |

## See Also

- [Getting Started Guide](GETTING_STARTED.md)
- [Examples](../examples/)
- [README](../README.md)
