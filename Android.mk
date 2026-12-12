#
# Copyright (C) 2018 The TwrpBuilder Open-Source Project
# Copyright (C) 2026 The j4-recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),j4primelte)
include $(call all-subdir-makefiles,$(LOCAL_PATH))
endif
