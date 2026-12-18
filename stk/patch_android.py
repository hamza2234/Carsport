#!/usr/bin/env python3
"""Build SuperTuxKart for Android without the optional custom-driver support.

The released dependency tarball ships libadrenotools without its
linkernsbypass submodule, so it cannot be compiled.  adrenotools is only used
to load user-supplied Vulkan drivers (and by mesa, which only matters for x86
emulators); phones fall back to the system GLES driver.  Drop both from the
build instead of failing.

Usage: python3 patch_android.py <path-to-stk-code>
"""
import sys

ADRENO_MARKER = "    # libadrenotools (for custom vulkan driver(s))"
MESA_MARKER = '        if [ ! -f "$DIRNAME/deps-$ARCH_OPTION/mesa.stamp" ]; then'


def drop_make_deps_blocks(path):
    s = open(path, encoding="utf-8").read()
    start = s.find(ADRENO_MARKER)
    if start < 0:
        return
    # The adrenotools and mesa blocks sit inside the same arm64-v8a guard.
    end = s.find("\n    fi\n", s.find('touch "$DIRNAME/deps-$ARCH_OPTION/mesa.stamp"',
                                      s.find(MESA_MARKER, start)))
    if end < 0:
        return
    open(path, "w", encoding="utf-8").write(s[:start] + s[end + len("\n    fi\n"):])


def drop_android_mk_modules(path):
    s = open(path, encoding="utf-8").read()
    for block in ("# libadrenotools\n", "# liblinkernsbypass\n"):
        i = s.find(block)
        if i < 0:
            continue
        j = s.find("endif\n\n", i)
        s = s[:i] + s[j + len("endif\n\n"):]
    s = s.replace(
        "ifeq ($(TARGET_ARCH_ABI), arm64-v8a)\n"
        "LOCAL_STATIC_LIBRARIES += libadrenotools liblinkernsbypass\n"
        "endif\n", "")
    s = s.replace("-I../lib/libadrenotools/include", "-I../lib/sdl2/include")
    open(path, "w", encoding="utf-8").write(s)


def drop_gradle_mesa(path):
    s = open(path, encoding="utf-8").read()
    s = s.replace(
        "            if (project.getProperty('compile_arch') == 'all' ||\n"
        "                project.getProperty('compile_arch') == 'arm64-v8a')\n"
        "            {\n"
        "                jniLibs.srcDirs = ['mesa']\n"
        "            }\n", "")
    open(path, "w", encoding="utf-8").write(s)


def drop_sdl2_custom_driver(path):
    """Disable the adrenotools call site but keep the version getter that
    stk-code links against."""
    try:
        s = open(path, encoding="utf-8").read()
    except FileNotFoundError:
        return
    s = s.replace('#include "adrenotools/driver.h"\n', "")
    i = s.find("#ifdef __aarch64__")
    j = s.find("#ifdef __aarch64__", i + 1) if i >= 0 else -1
    if j >= 0:
        s = s[:j] + "#if 0" + s[j + len("#ifdef __aarch64__"):]
    open(path, "w", encoding="utf-8").write(s)


def main():
    root = sys.argv[1].rstrip("/")
    drop_make_deps_blocks(root + "/android/make_deps.sh")
    drop_android_mk_modules(root + "/android/Android.mk")
    drop_gradle_mesa(root + "/android/build.gradle")
    drop_sdl2_custom_driver(root + "/lib/sdl2/src/video/android/SDL_androidvulkan.c")
    print("android patch applied")


if __name__ == "__main__":
    main()
