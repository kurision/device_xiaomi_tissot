#
# Copyright (C) 2017-2021 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from common msm8953-common
include device/xiaomi/msm8953-common/BoardConfigCommon.mk

# mac80211 requires the AP interface to be down when changing its MAC address.
WIFI_AVOID_IFACE_RESET_MAC_CHANGE :=

# wcn36xx cannot run a station and hotspot on different channels.
WIFI_HAL_INTERFACE_COMBINATIONS := {{{STA, AP}, 1}}

DEVICE_PATH := device/xiaomi/tissot

# Display
TARGET_SCREEN_DENSITY := 400

# Filesystem
BOARD_USES_RECOVERY_AS_BOOT := true
TARGET_NO_RECOVERY := true

# Kernel
TARGET_KERNEL_CONFIG += vendor/tissot.config

# The 6.18 port kernel, staged as a prebuilt by stage-kernel.sh
-include device/xiaomi/tissot-kernel/BoardConfigKernel.mk

# A/B
AB_OTA_PARTITIONS += \
    boot \
    product \
    system \
    system_ext \
    vendor

# Partitions: system, system_ext, product and vendor are logical partitions
# in super (repartitioned: one block device, metadata on super itself, not
# retrofit). system_a/system_b remain as 1 MiB stubs only for the
# bootloader; vendor_a/vendor_b are gone. odm stays folded into vendor.
BOARD_SUPER_PARTITION_SIZE := 6504316928 # 12703744 sectors, 6203 MiB
BOARD_SUPER_PARTITION_GROUPS := xiaomi_dynamic_partitions
# Virtual A/B keeps one real slot in super, so the group may take all of
# super except the LP metadata (3 slots x 64 KiB, x2 copies, plus geometry
# and the 4 KiB reserved area): leave 4 MiB.
BOARD_XIAOMI_DYNAMIC_PARTITIONS_SIZE := 6500122624 # super - 4 MiB
BOARD_XIAOMI_DYNAMIC_PARTITIONS_PARTITION_LIST := \
    product \
    system \
    system_ext \
    vendor

# Build super.img (sparse) next to the other images, for the first flash
# after repartitioning and for lpdump checks.
BOARD_BUILD_SUPER_IMAGE_BY_DEFAULT := true

BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4

# Leave room in the logical images for GApps flashed afterwards, with
# LineageOS's common sizes (90 MiB in system and system_ext, where
# MindTheGapps puts its framework apps and addon.d). Product keeps the
# 1.5 GiB this device has used so far, above the common 1.1 GiB for
# Virtual A/B. Don't share duplicate ext4 blocks: that makes the image
# read-only to recovery and to flashed packages.
BOARD_PRODUCTIMAGE_PARTITION_RESERVED_SIZE := 1610612736
include vendor/lineage/config/BoardConfigReservedSize.mk
BOARD_EXT4_SHARE_DUP_BLOCKS := false
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4

TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR := vendor

# Properties
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Thermal HAL policy
BOARD_VENDOR_SEPOLICY_DIRS += hardware/linaro/libpm/sepolicy/thermal

# Recovery
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/rootdir/etc/fstab.qcom

# Security Patch Level
VENDOR_SECURITY_PATCH := 2020-05-05

# Inherit the proprietary files
include vendor/xiaomi/tissot/BoardConfigVendor.mk