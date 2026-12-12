#
# Copyright (C) 2026 The j4-recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#
# OrangeFox-specific build variables for the Galaxy J4+ (j4primelte).
#
# Included from BoardConfig.mk (OF_* variables in .mk files are processed;
# FOX_* variables must be exported from vendorsetup.sh instead).
#

# Enable the OrangeFox WLAN subsystem (GUI WLAN page, `fox wlan` CLI,
# wpa_supplicant/wpa_cli/dhcptool wiring in bootable/recovery).
# The actual driver bring-up lives in recovery/root/system/bin/wifi-start.sh.
OF_ENABLE_WLAN := 1

OF_MAINTAINER := ilovelinux774
