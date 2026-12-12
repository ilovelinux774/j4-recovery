#!/bin/bash
#
# Copyright (C) 2026 The j4-recovery Project
#
# OrangeFox build variables for the Galaxy J4+ (j4primelte).
# FOX_* variables MUST live in a shell script (they are ignored in .mk files).
#
# For local builds run this first (the CI workflow sets it automatically):
#   export FOX_BUILD_DEVICE=j4primelte
#

if [[ ${FOX_BUILD_DEVICE:-} == j4primelte ]]; then
    export FOX_TARGET_DEVICES="j4primelte"
    export FOX_USE_UPDATED_MAGISKBOOT=1
    # Size trims for the 32 MB recovery partition (gzip build was 47.5 MB,
    # LZMA still 35.7 MB > 33,554,432 B):
    # - no standalone busybox (nothing in this tree needs it; toybox suffices)
    # - vanilla build: skips the MIUI-oriented OrangeFox extras; the wiki
    #   recommends it for non-Xiaomi devices anyway
    # - no InfoZip zip binary (~275 KB; zip installs use the internal code)
    export FOX_VANILLA_BUILD=1
    export FOX_REMOVE_ZIP_BINARY=1
fi
