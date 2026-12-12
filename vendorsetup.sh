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
    export FOX_USE_BUSYBOX_BINARY=1
    export FOX_USE_UPDATED_MAGISKBOOT=1
fi
