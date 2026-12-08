#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/twrp_p7885.mk \
    $(LOCAL_DIR)/omni_p7885.mk

COMMON_LUNCH_CHOICES := \
    twrp_p7885-user \
    twrp_p7885-userdebug \
    twrp_p7885-eng \
    omni_p7885-user \
    omni_p7885-userdebug \
    omni_p7885-eng
