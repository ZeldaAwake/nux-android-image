#
# BoardConfig.mk — Board-level configuration for Nux virtual device
#

# ── Architecture ──

TARGET_ARCH := x86_64
TARGET_ARCH_VARIANT := x86_64
TARGET_CPU_ABI := x86_64
TARGET_CPU_VARIANT := generic

TARGET_2ND_ARCH := x86
TARGET_2ND_ARCH_VARIANT := x86_64
TARGET_2ND_CPU_ABI := x86
TARGET_2ND_CPU_VARIANT := generic

# ── Native Bridge (ARM translation) ──

TARGET_NATIVE_BRIDGE_ARCH := arm64
TARGET_NATIVE_BRIDGE_ARCH_VARIANT := armv8-a
TARGET_NATIVE_BRIDGE_CPU_VARIANT := generic
TARGET_NATIVE_BRIDGE_ABI := arm64-v8a
TARGET_NATIVE_BRIDGE_2ND_ARCH := arm
TARGET_NATIVE_BRIDGE_2ND_ARCH_VARIANT := armv7-a-neon
TARGET_NATIVE_BRIDGE_2ND_CPU_VARIANT := generic
TARGET_NATIVE_BRIDGE_2ND_ABI := armeabi-v7a armeabi

# Include all files in system image (bionic native_bridge bootstrap libs
# are compiled but not in the install manifest — need unfiltered image)
BUILD_BROKEN_INCORRECT_PARTITION_IMAGES := true

# ── Kernel (prebuilt, following cuttlefish pattern) ──

TARGET_KERNEL_USE := 6.12
TARGET_KERNEL_ARCH := x86_64

SYSTEM_DLKM_SRC := kernel/prebuilts/$(TARGET_KERNEL_USE)/$(TARGET_KERNEL_ARCH)
KERNEL_MODULES_PATH := \
    kernel/prebuilts/common-modules/virtual-device/$(TARGET_KERNEL_USE)/$(subst _,-,$(TARGET_KERNEL_ARCH))

TARGET_KERNEL_PATH := $(SYSTEM_DLKM_SRC)/kernel-$(TARGET_KERNEL_USE)
PRODUCT_COPY_FILES += $(TARGET_KERNEL_PATH):kernel

BOARD_KERNEL_CMDLINE := \
    console=ttyS0 \
    androidboot.hardware=nux_emulator \
    androidboot.selinux=permissive \
    androidboot.boot_devices=pci0000:00 \
    loop.max_part=7

BOARD_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_ARGS := --header_version $(BOARD_BOOT_HEADER_VERSION)

# Modules needed in ramdisk for early boot
# Some are in SYSTEM_DLKM_SRC (kernel/prebuilts), others in KERNEL_MODULES_PATH (virtual-device)

# Modules from kernel/prebuilts/6.12/x86_64/ (core virtio transport)
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := \
    $(SYSTEM_DLKM_SRC)/virtio_blk.ko \
    $(SYSTEM_DLKM_SRC)/virtio_pci.ko \
    $(SYSTEM_DLKM_SRC)/virtio_pci_modern_dev.ko \
    $(SYSTEM_DLKM_SRC)/virtio_pci_legacy_dev.ko \
    $(SYSTEM_DLKM_SRC)/virtio_balloon.ko \
    $(SYSTEM_DLKM_SRC)/virtio_console.ko

# Modules from kernel/prebuilts/common-modules/virtual-device/6.12/x86-64/
BOARD_VENDOR_RAMDISK_KERNEL_MODULES += \
    $(KERNEL_MODULES_PATH)/failover.ko \
    $(KERNEL_MODULES_PATH)/nd_virtio.ko \
    $(KERNEL_MODULES_PATH)/net_failover.ko \
    $(KERNEL_MODULES_PATH)/virtio_dma_buf.ko \
    $(KERNEL_MODULES_PATH)/virtio-gpu.ko \
    $(KERNEL_MODULES_PATH)/virtio_input.ko \
    $(KERNEL_MODULES_PATH)/virtio_net.ko \
    $(KERNEL_MODULES_PATH)/virtio-rng.ko \
    $(KERNEL_MODULES_PATH)/virtio_snd.ko

# ── Partitions ──

TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := false

BOARD_SYSTEMIMAGE_PARTITION_SIZE := 4294967296    # 4 GB
BOARD_VENDORIMAGE_PARTITION_SIZE := 536870912     # 512 MB
BOARD_USERDATAIMAGE_PARTITION_SIZE := 8589934592  # 8 GB
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864        # 64 MB

BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4

TARGET_COPY_OUT_VENDOR := vendor

# ── Filesystem ──

BOARD_FLASH_BLOCK_SIZE := 4096

# ── SELinux ──

BOARD_VENDOR_SEPOLICY_DIRS += device/nux/nux_emulator/sepolicy

# ── GPU ──

BOARD_GPU_DRIVERS := gfxstream
TARGET_USES_GFXSTREAM := true

# ── Audio ──

BOARD_USES_GENERIC_AUDIO := false

# ── Network ──

# virtio-net only, no WiFi hardware

# ── Recovery ──

TARGET_NO_RECOVERY := true

# ── Treble ──

BOARD_VNDK_VERSION := current

# ── ARM Translation (board-level ABI config) ──

-include vendor/nux/arm-translation/board/native_bridge_arm_on_x86.mk
