#
# Copyright (C) 2017-2021 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from msm8953-common
$(call inherit-product, device/xiaomi/msm8953-common/msm8953.mk)

$(call inherit-product, $(SRC_TARGET_DIR)/product/product_launched_with_n_mr1.mk)

# Dynamic partitions (launch-style super, not retrofit)
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Lineage addon.d needs writable kernel dm-snapshot targets in postinstall.
# vabc_features.mk selects snapuserd even with compression set to none.
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch.mk)

# Keep snapuserd available for existing compressed snapshots during migration.
PRODUCT_PACKAGES += \
    snapuserd_ramdisk \
    snapuserd.recovery

# fastbootd (in recovery) flashes the logical partitions
PRODUCT_PACKAGES += \
    android.hardware.fastboot-service.example_recovery \
    fastbootd

# Screen density
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xxhdpi

# Boot animation
TARGET_SCREEN_HEIGHT := 1920
TARGET_SCREEN_WIDTH := 1080

# A/B
AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

PRODUCT_PACKAGES += \
    otapreopt_script

# Boot control
PRODUCT_PACKAGES += \
    android.hardware.boot-service.qti \
    android.hardware.boot-service.qti.recovery

# Audio configuration
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/audio/audio_platform_info.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_platform_info.xml \
    $(LOCAL_PATH)/audio/audio_platform_info.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_platform_info_intcodec.xml \
    $(LOCAL_PATH)/audio/mixer_paths_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths_mtp.xml \
    $(LOCAL_PATH)/audio/mixer_paths_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml

# OpenCL: expose the vendor libOpenCL to apps
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/public.libraries.txt:$(TARGET_COPY_OUT_VENDOR)/etc/public.libraries.txt

# Camera
PRODUCT_PACKAGES += \
    camera.msm8953

# ConsumerIr
PRODUCT_PACKAGES += \
    android.hardware.ir-service.example

# Fstab
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/fstab.qcom:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.qcom \
    $(LOCAL_PATH)/rootdir/etc/fstab.qcom:$(TARGET_COPY_OUT_RECOVERY)/root/first_stage_ramdisk/fstab.qcom

# Gatekeeper
PRODUCT_PACKAGES += \
    android.hardware.gatekeeper@1.0-impl \
    android.hardware.gatekeeper@1.0-service

# Keymaster
PRODUCT_PACKAGES += \
    android.hardware.keymaster@3.0-impl \
    android.hardware.keymaster@3.0-service

# Overlay
PRODUCT_PACKAGES += \
    FrameworksResOverlayTissot

DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay-lineage

# Sensors
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/sensors/sensor_def_qcomdev.conf:$(TARGET_COPY_OUT_VENDOR)/etc/sensors/sensor_def_qcomdev.conf

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH) \
    hardware/xiaomi

# Thermal
PRODUCT_PACKAGES += android.hardware.thermal-service.linaro-generic
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/thermal/thermal.json:$(TARGET_COPY_OUT_VENDOR)/etc/thermal.json

# Touch HAL
PRODUCT_PACKAGES += \
    vendor.lineage.touch-service.xiaomi

# Update engine
PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier

# Inherit the proprietary files
$(call inherit-product, vendor/xiaomi/tissot/tissot-vendor.mk)

# Keep Venus available at early boot. ADSP and WCNSS use the modem partition.
PRODUCT_COPY_FILES += \
    vendor/xiaomi/tissot/proprietary/firmware/venus.b00:$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware/venus.b00 \
    vendor/xiaomi/tissot/proprietary/firmware/venus.b01:$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware/venus.b01 \
    vendor/xiaomi/tissot/proprietary/firmware/venus.b02:$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware/venus.b02 \
    vendor/xiaomi/tissot/proprietary/firmware/venus.b03:$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware/venus.b03 \
    vendor/xiaomi/tissot/proprietary/firmware/venus.b04:$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware/venus.b04 \
    vendor/xiaomi/tissot/proprietary/firmware/venus.mdt:$(TARGET_COPY_OUT_RECOVERY)/root/lib/firmware/venus.mdt
