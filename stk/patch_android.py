#!/usr/bin/env python3
"""Strip the mesa / adrenotools pieces from the SuperTuxKart Android build.

They only provide software GL for x86 emulators and a custom Vulkan driver
loader, and they need a separate source package that the released
dependencies tarball does not ship.  Phones use the system GLES driver.

Usage: python3 patch_android.py <path-to-stk-code>
"""
import re
import sys


def patch_make_deps(path):
    s = open(path, encoding="utf-8").read()
    start = s.find("    # libadrenotools (for custom vulkan driver(s))")
    if start < 0:
        return False
    # The block ends with the closing "fi" of the arm64-v8a guard.
    end = s.find("\n    fi\n", s.find("mesa.stamp\" ]", start))
    if end < 0:
        return False
    s = s[:start] + s[end + len("\n    fi\n"):]
    open(path, "w", encoding="utf-8").write(s)
    return True


def patch_android_mk(path):
    s = open(path, encoding="utf-8").read()
    s = re.sub(
        r"# libadrenotools\n.*?\nendif\n\n", "", s, flags=re.S)
    s = re.sub(
        r"# liblinkernsbypass\n.*?\nendif\n\n", "", s, flags=re.S)
    s = s.replace(
        "ifeq ($(TARGET_ARCH_ABI), arm64-v8a)\n"
        "LOCAL_STATIC_LIBRARIES += libadrenotools liblinkernsbypass\n"
        "endif\n", "")
    # Keep the line (and its continuation) but drop the adrenotools include path.
    s = s.replace("-I../lib/libadrenotools/include", "-I../lib/sdl2/include")
    open(path, "w", encoding="utf-8").write(s)


def patch_build_gradle(path):
    s = open(path, encoding="utf-8").read()
    s = s.replace(
        "            if (project.getProperty('compile_arch') == 'all' ||\n"
        "                project.getProperty('compile_arch') == 'arm64-v8a')\n"
        "            {\n"
        "                jniLibs.srcDirs = ['mesa']\n"
        "            }\n", "")
    open(path, "w", encoding="utf-8").write(s)


def main():
    root = sys.argv[1].rstrip("/") + "/android"
    print("make_deps:", patch_make_deps(root + "/make_deps.sh"))
    patch_android_mk(root + "/Android.mk")
    patch_build_gradle(root + "/build.gradle")


if __name__ == "__main__":
    main()
