"""Public build rules for Green Hills embedded C/C++ development."""

load("//rules:embedded.bzl", _gh_embedded_binary = "gh_embedded_binary", _gh_embedded_library = "gh_embedded_library")

# Re-export rules
gh_embedded_binary = _gh_embedded_binary
gh_embedded_library = _gh_embedded_library
