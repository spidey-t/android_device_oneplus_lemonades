#
# Copyright (C) 2026 AERA Recovery Project contributors
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/oneplus/lemonades

# OnePlus 9R launched with Android 11 and uses dynamic partitions.
BOARD_SHIPPING_API_LEVEL := 30
PRODUCT_SHIPPING_API_LEVEL := 30
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Qualcomm Kona display stack properties used by the recovery graphics HAL.
PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.egl=adreno \
    ro.hardware.gralloc=kona

# The OnePlus 9R stock vendor advertises Virtual A/B. Recovery must report the
# same, otherwise update_engine treats the shared super as classic A/B and
# rejects the target slot's group sizes for exceeding half of the super.
PRODUCT_VENDOR_PROPERTIES += \
    ro.virtual_ab.enabled=true

# Qualcomm FBE decryption helpers are provided by AERA's qcom recovery tree.
PRODUCT_PACKAGES += \
    qcom_decrypt \
    qcom_decrypt_fbe

# A/B sideload needs a boot control HAL. Use Qualcomm's HIDL 1.1
# implementation (libboot_control_qti + libgptutils), which drives the GPT
# entry attributes *and* the canonical partition type GUIDs that the OnePlus
# ABL uses to pick a boot slot. It is copied into the recovery ramdisk below.
PRODUCT_PACKAGES += \
    android.hardware.boot@1.1-impl \
    bootctrl.kona

# Recovery's QSEECom/FBE runtime must use the blobs extracted from this 9R's
# SM8250 vendor images, rather than the different opkona recovery prebuilts.
PRODUCT_COPY_FILES += \
    vendor/oneplus/lemonades/proprietary/vendor/bin/hw/android.hardware.keymaster@4.1-service-qti:$(TARGET_COPY_OUT_RECOVERY)/root/system/bin/android.hardware.keymaster@4.1-service-qti \
    vendor/oneplus/sm8250-common/proprietary/vendor/bin/hw/android.hardware.gatekeeper@1.0-service-qti:$(TARGET_COPY_OUT_RECOVERY)/root/system/bin/android.hardware.gatekeeper@1.0-service-qti \
    vendor/oneplus/sm8250-common/proprietary/vendor/bin/qseecomd:$(TARGET_COPY_OUT_RECOVERY)/root/system/bin/qseecomd \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libQSEEComAPI.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libQSEEComAPI.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libdiag.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libdiag.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libdrmfs.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libdrmfs.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libkeymasterdeviceutils.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libkeymasterdeviceutils.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libkeymasterprovision.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libkeymasterprovision.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libkeymasterutils.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libkeymasterutils.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/librpmb.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/librpmb.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libssd.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libssd.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libqcbor.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libqcbor.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libqtikeymaster4.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libqtikeymaster4.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libspcom.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libspcom.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/hw/android.hardware.gatekeeper@1.0-impl-qti.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/hw/android.hardware.gatekeeper@1.0-impl-qti.so

# VINTF manifests consumed by the recovery-side service managers.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt/systemmanifest.xml:$(TARGET_COPY_OUT_RECOVERY)/root/system/manifest.xml \
    $(LOCAL_PATH)/prebuilt/vendormanifest.xml:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/manifest.xml \
    system/core/libprocessgroup/profiles/task_profiles.json:$(TARGET_COPY_OUT_RECOVERY)/root/system/etc/task_profiles.json

# AERA WLAN recovery init/scripts (lemonades/sm8250/QCA6390). Unofficial test;
# CNSS/QRTR/firmware paths adapted from sm8250 AERA reference + sm8250-common blobs.
# 40ms_RTP.bin staged in ramdisk; init copies it post modem-mount where needed.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/recovery/root/init.recovery.wifi.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.wifi.rc \
    $(LOCAL_PATH)/recovery/root/system/bin/aera-wpa-supplicant.sh:$(TARGET_COPY_OUT_RECOVERY)/root/system/bin/aera-wpa-supplicant.sh \
    $(LOCAL_PATH)/recovery/root/system/bin/aera-wlan-prepare.sh:$(TARGET_COPY_OUT_RECOVERY)/root/system/bin/aera-wlan-prepare.sh \
    $(LOCAL_PATH)/recovery/root/vendor/firmware/aera/40ms_RTP.bin:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/aera/40ms_RTP.bin \
    vendor/oneplus/sm8250-common/proprietary/vendor/bin/qrtr-ns:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/bin/qrtr-ns \
    vendor/oneplus/sm8250-common/proprietary/vendor/bin/pd-mapper:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/bin/pd-mapper \
    vendor/oneplus/sm8250-common/proprietary/vendor/bin/cnss-daemon:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/bin/cnss-daemon \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libqrtr.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libqrtr.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libqmi_cci.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libqmi_cci.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libqmi_common_so.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libqmi_common_so.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libqmi_encdec.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libqmi_encdec.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libqmi_csi.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libqmi_csi.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libidl.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libidl.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libperipheral_client.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libperipheral_client.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libmdmdetect.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libmdmdetect.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/libqmiservices.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libqmiservices.so \
    vendor/oneplus/sm8250-common/proprietary/vendor/lib64/liboemnvbk_img_helper.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/liboemnvbk_img_helper.so \
    vendor/oneplus/sm8250-common/proprietary/odm/vendor/etc/wifi/WCNSS_qcom_cfg.ini:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/firmware/wlan/qca_cld/WCNSS_qcom_cfg.ini \
    $(LOCAL_PATH)/recovery/root/vendor/etc/wifi/wpa_supplicant.conf:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/etc/wifi/wpa_supplicant.conf \
    $(LOCAL_PATH)/recovery/root/vendor/lib64/libjson.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib64/libjson.so

RECOVERY_LIBRARY_SOURCE_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/libion.so \
    $(TARGET_OUT_VENDOR_SHARED_LIBRARIES)/libcld80211.so

PRODUCT_PACKAGES += libcld80211
PRODUCT_SOONG_NAMESPACES += hardware/qcom/wlan/legacy

PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

$(call inherit-product, $(LOCAL_PATH)/aera_lemonades.mk)
