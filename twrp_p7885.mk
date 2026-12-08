#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/unisoc/p7885

# 64-bit recovery userspace.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)

# Base AOSP product. Required to populate TARGET_ROOT_OUT used by recovery packaging.
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Android devices without a dedicated recovery partition use the generic
# ramdisk model and place recovery resources in vendor_boot.
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)

# TWRP common configuration.
$(call inherit-product, vendor/twrp/config/common.mk)

# Device-specific configuration.
$(call inherit-product, device/unisoc/p7885/device.mk)

# OrangeFox-specific settings (inherited only if the file exists).
$(call inherit-product-if-exists, $(DEVICE_PATH)/fox_p7885.mk)

PRODUCT_DEVICE := p7885
PRODUCT_NAME := twrp_p7885
PRODUCT_BRAND := SY00001
PRODUCT_MODEL := eCloudPad25PDC
PRODUCT_MANUFACTURER := UNISOC

PRODUCT_GMS_CLIENTID_BASE := android-unisoc

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="uis7885_2h10_native-user 13 TP1A.220624.014 R2025122620 release-keys"

BUILD_FINGERPRINT := SY00001/uis7885_2h10_native/uis7885_2h10:13/TP1A.220624.014/R2025122620:user/release-keys
