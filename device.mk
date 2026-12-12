#
# Copyright (C) 2022 The Android Open Source Project
# Copyright (C) 2026 The j4-recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/samsung/j4primelte

# Shipping API level (device launched with Android 8.1)
PRODUCT_SHIPPING_API_LEVEL := 27

# Crypto (FDE with footer on this device)
TW_INCLUDE_CRYPTO := true

# Recovery libs
# libnetutils.so is required by dhcptool (OrangeFox WLAN DHCP), see
# bootable/recovery docs/wlan.md.
RECOVERY_LIBRARY_SOURCE_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/libnetutils.so
