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

# Virtual A/B with compression. android_t_baseline is the VABC set that
# does not pull in vendor_boot ramdisk modules (compression.mk installs
# snapuserd.vendor_ramdisk); tissot has no vendor_boot, so the first-stage
# copies are added below instead.
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/android_t_baseline.mk)
PRODUCT_VIRTUAL_AB_COMPRESSION_METHOD := lz4
# The 64 KiB compression factor from android_t_baseline needs COW v3;
# shipping API 25 would otherwise default to v2 (core/product_config.mk).
PRODUCT_VIRTUAL_AB_COW_VERSION := 3

# First stage runs from the recovery-as-boot ramdisk: ramdisk modules land
# in recovery/root/first_stage_ramdisk (soong android/paths.go), where init
# finds /system/bin/snapuserd after switching root. snapuserd.recovery is
# for recovery mode (sideload or merge from recovery).
PRODUCT_PACKAGES += \
    e2fsck_ramdisk \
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

# The 6.18 port kernel: ramdisk firmware, staged by stage-kernel.sh
-include device/xiaomi/tissot-kernel/kernel.mk
