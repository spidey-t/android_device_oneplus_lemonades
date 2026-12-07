#
# Copyright (C) 2026 AERA Recovery Project contributors
#
# SPDX-License-Identifier: Apache-2.0
#

$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)
$(call inherit-product, vendor/twrp/config/common.mk)
$(call inherit-product, device/oneplus/lemonades/device.mk)

PRODUCT_DEVICE := lemonades
PRODUCT_NAME := twrp_lemonades
PRODUCT_BRAND := OnePlus
PRODUCT_MODEL := OnePlus 9R
PRODUCT_MANUFACTURER := OnePlus
PRODUCT_RELEASE_NAME := lemonades
PRODUCT_GMS_CLIENTID_BASE := android-oneplus

AERA_STATUS_ICONS_ALIGN := center
