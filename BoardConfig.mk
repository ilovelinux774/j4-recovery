#
# Copyright (C) 2018 The TwrpBuilder Open-Source Project
# Copyright (C) 2023 SebaUbuntu's TWRP device tree generator
# Copyright (C) 2026 The j4-recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#
# OrangeFox / TWRP device tree for Samsung Galaxy J4+ (2018)
#   Model:  SM-J415F / SM-J415FM / SM-J415DS / SM-J415GN
#   Codename: j4primelte   Platform: msm8937 (Snapdragon 425)
#

DEVICE_PATH := device/samsung/j4primelte

# OrangeFox build variables (OF_ENABLE_WLAN turns on the OrangeFox WLAN
# subsystem: GUI page, `fox wlan` CLI, wpa_supplicant/dhcptool wiring).
# MUST be included from here so the variables are visible to
# bootable/recovery/Android.mk (same pattern as ofrp_device_xiaomi_munch).
include $(DEVICE_PATH)/fox_j4primelte.mk

# For building with minimal manifest
ALLOW_MISSING_DEPENDENCIES := true

# Architecture
# arm64 kernel with a 32-bit secondary arch: this is how the official
# TWRP 3.7.0 for j4primelte is built (TeamWin/android_device_samsung_j4primelte)
# and it is proven to boot on this device. Stock userspace is 32-bit.
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_BOARD_SUFFIX := _64
TARGET_USES_64_BIT_BINDER := true

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := msm8937
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# Platform
TARGET_BOARD_PLATFORM := msm8937
PRODUCT_PLATFORM := $(TARGET_BOARD_PLATFORM)
TARGET_BOARD_PLATFORM_GPU := qcom-adreno308

# Assert
TARGET_OTA_ASSERT_DEVICE := j4primelte

# Kernel (prebuilt, gzip Image + appended dtb - same file the official
# TWRP 3.7.0 for this device ships. The prima/WCNSS WLAN driver, cfg80211
# and WCNSS core are all BUILT INTO this kernel - verified by string
# inspection (cfg80211: 344 hits, wlan_hdd: 362 hits, prima: 88 hits).
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := $(TARGET_KERNEL_ARCH)
BOARD_KERNEL_IMAGE_NAME := Image
TARGET_FORCE_PREBUILT_KERNEL := true
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/Image

BOARD_KERNEL_BASE := 0x80000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_RAMDISK_OFFSET := 0x02000000
BOARD_KERNEL_TAGS_OFFSET := 0x01e00000
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)

# firmware_class.path points the kernel firmware loader at the ramdisk
# directory that wifi-start.sh populates with symlinks to the stock
# firmware on /vendor and /firmware (modem partition) at runtime.
BOARD_KERNEL_CMDLINE := console=null androidboot.hardware=qcom msm_rtb.filter=0x237 ehci-hcd.park=3 androidboot.bootdevice=7824900.sdhci lpm_levels.sleep_disabled=1 androidboot.selinux=permissive firmware_class.path=/system/etc/firmware

# Partitions
# Sizes read off the device's own PIT (57 entries, 512-byte blocks):
#   BOOT    = 65536 blocks = 32 MB   (this is what the bootloader loads!)
#   RECOVERY= 65536 blocks = 32 MB
# The recovery image MUST stay under 32 MB - the CI workflow checks this.
BOARD_FLASH_BLOCK_SIZE := 131072 # (BOARD_KERNEL_PAGESIZE * 64)
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 33554432
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2453520000
BOARD_VENDORIMAGE_PARTITION_SIZE := 106954752
BOARD_CACHEIMAGE_PARTITION_SIZE := 295698432
BOARD_USERDATAIMAGE_PARTITION_SIZE := 12348030976 # 25765059584 - 16384
BOARD_HAS_LARGE_FILESYSTEM := true

# File systems
TARGET_USERIMAGES_USE_EXT4 := true
BOARD_SYSTEMIMAGE_PARTITION_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor

# No AVB: this device has no vbmeta partition (verified from the PIT).

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery.fstab

# The 32 MB recovery partition cannot hold a gzip-compressed OrangeFox
# ramdisk (gzip build: 47,519,744 B > 33,554,432 B). The kernel has
# CONFIG_RD_LZMA=y (j4primelte_defconfig), so LZMA-compress the recovery
# ramdisk via the official OrangeFox switch (auto-sets
# BOARD_RAMDISK_USE_LZMA). OrangeFox trees for small partitions use this.
OF_USE_LZMA_COMPRESSION := 1
BOARD_RAMDISK_USE_LZMA := true
TARGET_USES_MKE2FS := true

# Security patch level / anti-rollback
VENDOR_SECURITY_PATCH := 2021-08-01
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := 2099-12-31
PLATFORM_VERSION := 16.1.0

# Display
TARGET_SCREEN_DENSITY := 280
TARGET_RECOVERY_PIXEL_FORMAT := RGBA_8888
RECOVERY_GRAPHICS_USE_LINELENGTH := true
TW_BRIGHTNESS_PATH := /sys/class/leds/lcd-backlight/brightness
TW_MAX_BRIGHTNESS := 255
TW_DEFAULT_BRIGHTNESS := 128
TW_SCREEN_BLANK_ON_BOOT := true

# TWRP / OrangeFox configuration
TW_THEME := portrait_hdpi
# Single-language UI: extra TWRP translations cost ramdisk space that the
# 32 MB recovery partition cannot afford (English default stays).
TW_EXTRA_LANGUAGES := false
TW_DEFAULT_LANGUAGE := en
TW_INPUT_BLACKLIST := hbtp_vm
TW_USE_TOOLBOX := true
TW_HAS_DOWNLOAD_MODE := true
TW_NO_REBOOT_BOOTLOADER := true
TW_INCLUDE_CRYPTO := true
TW_IGNORE_MISC_WIPE_DATA := true
BOARD_SUPPRESS_SECURE_ERASE := true
BOARD_SUPPRESS_EMMC_WIPE := true
BOARD_USES_MMCUTILS := true
BOARD_RECOVERY_SWIPE := true
TARGET_RECOVERY_QCOM_RTC_FIX := true
