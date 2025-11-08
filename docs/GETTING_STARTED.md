# Getting Started with Green Hills Bazel Rules

This guide will help you set up and use the Bazel rules for Green Hills embedded C/C++ development.

## Step 1: Install Prerequisites

### Install Bazel

Download and install Bazel 7.0.0 or later:

```bash
# On Linux
sudo apt install bazel

# Or download from https://bazel.build/install
```

### Install Green Hills MULTI

Ensure you have Green Hills MULTI toolchain installed. The typical installation path is:
- Linux: `/opt/greenhills/multi`
- Windows: `C:\ghs\multi`

## Step 2: Set Up Your Environment

### Configure Environment Variables

Add to your `~/.bashrc` or `~/.zshrc`:

```bash
export GHS_TOOLCHAIN_PATH=/opt/greenhills/multi
export PATH=$GHS_TOOLCHAIN_PATH/bin:$PATH
```

Reload your shell:

```bash
source ~/.bashrc
```

### Verify Installation

Check that Green Hills tools are accessible:

```bash
which cxarm
which ccarm
```

## Step 3: Create a New Project

### Initialize Workspace

Create a new directory for your project:

```bash
mkdir my_embedded_project
cd my_embedded_project
```

### Create WORKSPACE and MODULE.bazel

Create `MODULE.bazel`:

```python
module(name = "my_embedded_project", version = "1.0.0")

bazel_dep(name = "rules_greenhills_embedded", version = "1.0.0")
bazel_dep(name = "platforms", version = "0.0.8")
bazel_dep(name = "rules_cc", version = "0.0.9")
```

Create `WORKSPACE`:

```python
workspace(name = "my_embedded_project")
```

### Create .bazelrc

Create `.bazelrc` for default configuration:

```
# Build configuration
build --action_env=GHS_TOOLCHAIN_PATH=/opt/greenhills/multi
build --copt=-Wall
build --copt=-Werror

# Default platform
build --platforms=@rules_greenhills_embedded//platforms:cortex_m4

# Verbose failures
build --verbose_failures

# Keep going on errors
build --keep_going
```

## Step 4: Create Your First Application

### Create Source Files

Create `main.c`:

```c
#include <stdint.h>

extern void uart_init(void);
extern void uart_puts(const char* str);

int main(void) {
    uart_init();
    uart_puts("Hello from Green Hills!\r\n");

    while (1) {
        __asm("nop");
    }

    return 0;
}

void Reset_Handler(void) {
    main();
    while (1);
}
```

### Create BUILD.bazel

Create `BUILD.bazel`:

```python
load("@rules_greenhills_embedded//:defs.bzl", "gh_embedded_binary")

gh_embedded_binary(
    name = "firmware",
    srcs = ["main.c"],
    copts = [
        "-cpu=cortexm4",
        "-thumb",
        "-O2",
    ],
    defines = [
        "TARGET_CORTEX_M4",
    ],
    linkopts = [
        "-nostdlib",
        "-Wl,--gc-sections",
    ],
    entry_point = "Reset_Handler",
)
```

## Step 5: Build Your Project

### Build the Binary

```bash
bazel build //:firmware
```

### Build Output

The compiled binary will be located at:

```
bazel-bin/firmware
```

### Generate HEX File

Add to your `BUILD.bazel`:

```python
genrule(
    name = "firmware_hex",
    srcs = [":firmware"],
    outs = ["firmware.hex"],
    cmd = "objcopy -O ihex $< $@",
)
```

Build:

```bash
bazel build //:firmware_hex
```

## Step 6: Building for Different Platforms

### ARM Cortex-M4

```bash
bazel build //:firmware --platforms=@rules_greenhills_embedded//platforms:cortex_m4
```

### PowerPC

```bash
bazel build //:firmware --platforms=@rules_greenhills_embedded//platforms:powerpc_e200
```

### ARM64

```bash
bazel build //:firmware --platforms=@rules_greenhills_embedded//platforms:cortex_a53
```

## Step 7: Using Libraries

### Create a Library

Create `lib/utils.h`:

```c
#ifndef UTILS_H
#define UTILS_H

#include <stdint.h>

uint32_t add(uint32_t a, uint32_t b);

#endif
```

Create `lib/utils.c`:

```c
#include "utils.h"

uint32_t add(uint32_t a, uint32_t b) {
    return a + b;
}
```

Create `lib/BUILD.bazel`:

```python
load("@rules_greenhills_embedded//:defs.bzl", "gh_embedded_library")

gh_embedded_library(
    name = "utils",
    srcs = ["utils.c"],
    hdrs = ["utils.h"],
    visibility = ["//visibility:public"],
)
```

### Use the Library

Update your root `BUILD.bazel`:

```python
gh_embedded_binary(
    name = "firmware",
    srcs = ["main.c"],
    deps = ["//lib:utils"],
    # ... other attributes
)
```

## Next Steps

- Review the [examples](../examples/) directory
- Read the [API documentation](API.md)
- Learn about [advanced features](ADVANCED.md)
- Check out [best practices](BEST_PRACTICES.md)

## Common Issues

### Issue: Compiler Not Found

**Solution:** Ensure `GHS_TOOLCHAIN_PATH` is set correctly:

```bash
export GHS_TOOLCHAIN_PATH=/opt/greenhills/multi
```

### Issue: Build Fails with Linker Errors

**Solution:** Check your linker script and ensure all startup files are included.

### Issue: Wrong Architecture

**Solution:** Specify the correct platform:

```bash
bazel build //:firmware --platforms=@rules_greenhills_embedded//platforms:cortex_m4
```

## Getting Help

- Check the [README](../README.md)
- Review [examples](../examples/)
- Open an issue on GitHub
