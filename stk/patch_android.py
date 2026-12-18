#!/usr/bin/env python3
"""Adapt the SuperTuxKart Android build to the released dependency tarball.

The tarball ships the library sources without a .git directory, so the
`git clone`/`git submodule` calls in make_deps.sh fail silently and leave an
empty build dir.  Copy the sources instead.  Mesa is skipped: it only provides
software GL for x86 emulators and takes a very long time to build.

Usage: python3 patch_android.py <path-to-stk-code>
"""
import sys


def patch_make_deps(path):
    s = open(path, encoding="utf-8").read()
    s = s.replace(
        'git clone "$DIRNAME/../lib/libadrenotools" '
        '"$DIRNAME/deps-$ARCH_OPTION/libadrenotools"',
        'cp -a -f "$DIRNAME/../lib/libadrenotools/." '
        '"$DIRNAME/deps-$ARCH_OPTION/libadrenotools"')
    s = s.replace("            git submodule update --init\n", "")

    start = s.find(
        '        if [ ! -f "$DIRNAME/deps-$ARCH_OPTION/mesa.stamp" ]; then')
    if start > 0:
        touch = s.find('touch "$DIRNAME/deps-$ARCH_OPTION/mesa.stamp"', start)
        end = s.find("\n        fi\n", touch)
        s = s[:start] + s[end + len("\n        fi\n"):]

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
    patch_make_deps(root + "/make_deps.sh")
    patch_build_gradle(root + "/build.gradle")
    print("android patch applied")


if __name__ == "__main__":
    main()
