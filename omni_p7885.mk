#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#
# OrangeFox 12.1 product makefile for China Mobile eCloudPad25PDC (p7885 / Unisoc UMS9620)
#
# OrangeFox 12.1 expects the "omni_" product name (lunch omni_<device>-eng).
# twrp_p7885.mk already inherits fox_p7885.mk (all OF_* OrangeFox
# settings), so this product reuses the exact same device + OrangeFox
# configuration and only overrides PRODUCT_NAME.

DEVICE_PATH := device/unisoc/p7885

$(call inherit-product, $(DEVICE_PATH)/twrp_p7885.mk)

PRODUCT_NAME := omni_p7885
