"""Build rules for Green Hills embedded C/C++ projects."""

def gh_embedded_library(
        name,
        srcs = [],
        hdrs = [],
        deps = [],
        includes = [],
        copts = [],
        defines = [],
        linkopts = [],
        visibility = None,
        **kwargs):
    """Creates a static library for embedded targets using Green Hills toolchain.

    Args:
        name: Name of the library target
        srcs: List of C/C++ source files
        hdrs: List of header files
        deps: List of dependencies
        includes: List of include directories
        copts: List of compiler options
        defines: List of preprocessor defines
        linkopts: List of linker options
        visibility: Visibility of the target
        **kwargs: Additional arguments passed to cc_library
    """
    native.cc_library(
        name = name,
        srcs = srcs,
        hdrs = hdrs,
        deps = deps,
        includes = includes,
        copts = copts + [
            # Green Hills specific flags
            "-Wall",
            "-Werror",
        ],
        defines = defines,
        linkopts = linkopts,
        linkstatic = True,
        visibility = visibility,
        **kwargs
    )

def gh_embedded_binary(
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
        **kwargs):
    """Creates an embedded binary using Green Hills toolchain.

    Args:
        name: Name of the binary target
        srcs: List of C/C++ source files
        deps: List of dependencies
        copts: List of compiler options
        defines: List of preprocessor defines
        linkopts: List of linker options
        linker_script: Linker script file (optional)
        additional_linker_inputs: Additional files needed for linking
        memory_map: Memory map file (optional)
        entry_point: Entry point symbol (default: _start)
        output_format: Output format (elf, hex, bin, srec)
        visibility: Visibility of the target
        **kwargs: Additional arguments passed to cc_binary
    """

    # Base linker options
    base_linkopts = linkopts + [
        "-nostartfiles",
        "-nostdlib",
    ]

    # Add linker script if provided
    linker_inputs = list(additional_linker_inputs)
    if linker_script:
        base_linkopts.append("-T$(location {})".format(linker_script))
        linker_inputs.append(linker_script)

    # Add memory map if provided
    if memory_map:
        base_linkopts.append("-Map=$(location {})".format(memory_map))
        linker_inputs.append(memory_map)

    # Add entry point if provided
    if entry_point:
        base_linkopts.append("-e{}".format(entry_point))

    native.cc_binary(
        name = name,
        srcs = srcs,
        deps = deps,
        copts = copts + [
            # Green Hills specific flags
            "-Wall",
            "-Werror",
        ],
        defines = defines,
        linkopts = base_linkopts,
        additional_linker_inputs = linker_inputs,
        linkstatic = True,
        visibility = visibility,
        **kwargs
    )

    # Generate additional output formats if requested
    if output_format == "hex":
        _generate_hex(name)
    elif output_format == "bin":
        _generate_bin(name)
    elif output_format == "srec":
        _generate_srec(name)

def _generate_hex(binary_name):
    """Generate Intel HEX format from ELF binary."""
    native.genrule(
        name = binary_name + "_hex",
        srcs = [":" + binary_name],
        outs = [binary_name + ".hex"],
        cmd = "$(location @bazel_tools//tools/cpp:objcopy) -O ihex $< $@",
        tools = ["@bazel_tools//tools/cpp:objcopy"],
    )

def _generate_bin(binary_name):
    """Generate raw binary format from ELF binary."""
    native.genrule(
        name = binary_name + "_bin",
        srcs = [":" + binary_name],
        outs = [binary_name + ".bin"],
        cmd = "$(location @bazel_tools//tools/cpp:objcopy) -O binary $< $@",
        tools = ["@bazel_tools//tools/cpp:objcopy"],
    )

def _generate_srec(binary_name):
    """Generate Motorola S-record format from ELF binary."""
    native.genrule(
        name = binary_name + "_srec",
        srcs = [":" + binary_name],
        outs = [binary_name + ".srec"],
        cmd = "$(location @bazel_tools//tools/cpp:objcopy) -O srec $< $@",
        tools = ["@bazel_tools//tools/cpp:objcopy"],
    )

def gh_embedded_test(
        name,
        srcs = [],
        deps = [],
        copts = [],
        defines = [],
        linkopts = [],
        size = "small",
        visibility = None,
        **kwargs):
    """Creates an embedded unit test.

    Args:
        name: Name of the test target
        srcs: List of C/C++ test source files
        deps: List of dependencies
        copts: List of compiler options
        defines: List of preprocessor defines
        linkopts: List of linker options
        size: Test size (small, medium, large, enormous)
        visibility: Visibility of the target
        **kwargs: Additional arguments passed to cc_test
    """
    native.cc_test(
        name = name,
        srcs = srcs,
        deps = deps,
        copts = copts,
        defines = defines,
        linkopts = linkopts,
        linkstatic = True,
        size = size,
        visibility = visibility,
        **kwargs
    )
