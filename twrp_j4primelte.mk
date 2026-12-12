#
# Copyright (C) 2022 The Android Open Source Project
# Copyright (C) 2026 The j4-recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from the base product configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

# 64-bit primary + 32-bit secondary (matches TARGET_2ND_ARCH := arm)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)

# Inherit from the j4primelte device
$(call inherit-product, device/samsung/j4primelte/device.mk)

# Inherit some common twrp stuff
$(call inherit-product, vendor/twrp/config/common.mk)

# Device identifier. This must come after all inclusions
PRODUCT_DEVICE := j4primelte
PRODUCT_NAME := twrp_j4primelte
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-J415F
PRODUCT_MANUFACTURER := samsung

PRODUCT_GMS_CLIENTID_BASE := android-samsung
