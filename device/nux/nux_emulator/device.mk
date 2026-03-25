#
# device.mk — Nux Emulator device configuration
#
# Defines packages, properties, and file copies for the virtual device.
#

DEVICE_PATH := device/nux/nux_emulator

# ── VINTF Manifest ──

DEVICE_MANIFEST_FILE += $(DEVICE_PATH)/manifest.xml

# ── System Packages ──

PRODUCT_PACKAGES += \
    Launcher3QuickStep \
    Settings \
    SettingsProvider \
    StorageManager \
    SystemUI

# ── virtio HALs ──

PRODUCT_PACKAGES += \
    android.hardware.graphics.allocator@4.0-service \
    android.hardware.graphics.mapper@4.0-impl \
    android.hardware.graphics.composer@2.4-service

# gfxstream guest HALs
PRODUCT_PACKAGES += \
    libgfxstream_gralloc \
    libgfxstream_hwcomposer \
    vulkan.gfxstream

# Software security HALs (no hardware TEE in VM)
PRODUCT_PACKAGES += \
    android.hardware.security.keymint-service

# Audio (virtio-snd)
PRODUCT_PACKAGES += \
    android.hardware.audio.service \
    android.hardware.audio@7.1-impl \
    audio.primary.default \
    audio.r_submix.default

# ── Hardware Feature Declarations ──

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.ethernet.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.ethernet.xml \
    frameworks/native/data/etc/android.hardware.vulkan.level-1.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.level-1.xml \
    frameworks/native/data/etc/android.hardware.vulkan.version-1_1.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.version-1_1.xml \
    frameworks/native/data/etc/android.software.vulkan.deqp.level-2023-03-01.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.vulkan.deqp.level.xml \
    frameworks/native/data/etc/android.hardware.opengles.aep.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.opengles.aep.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.software.app_widgets.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.app_widgets.xml

# Explicitly declare absent hardware
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/permissions/nux_excluded_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/nux_excluded_hardware.xml

# ── fstab ──

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/fstab.nux:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.nux \
    $(DEVICE_PATH)/fstab.nux:$(TARGET_COPY_OUT_RAMDISK)/fstab.nux

# ── Init scripts ──

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/init.nux.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.nux.rc

# ── Properties: ADB & Debug ──

PRODUCT_PROPERTY_OVERRIDES += \
    ro.adb.secure=0 \
    persist.sys.usb.config=adb \
    ro.debuggable=1 \
    service.adb.root=1

# ── Properties: Setup Wizard ──

PRODUCT_PROPERTY_OVERRIDES += \
    ro.setupwizard.mode=DISABLED \
    ro.setupwizard.wifi_required=false

# ── Properties: Emulator Optimizations ──

PRODUCT_PROPERTY_OVERRIDES += \
    debug.hwui.renderer=skiagl \
    ro.surface_flinger.max_frame_buffer_acquired_buffers=3 \
    ro.hardware.egl=gfxstream \
    ro.hardware.vulkan=gfxstream \
    ro.hardware.gralloc=gfxstream \
    ro.opengles.version=196610

# ── Properties: Performance Defaults ──

PRODUCT_PROPERTY_OVERRIDES += \
    persist.sys.animator_duration_scale=0.5 \
    persist.sys.transition_animation_scale=0.5 \
    persist.sys.window_animation_scale=0.5 \
    settings.screen_off_timeout=1800000 \
    settings.stay_on_while_plugged_in=3

# ── Properties: Device Identity (spoofable by Nux config) ──

PRODUCT_PROPERTY_OVERRIDES += \
    ro.product.model=Pixel 9 \
    ro.product.manufacturer=Google

# ── ARM Translation ──

$(call inherit-product-if-exists, vendor/nux/arm-translation/arm-translation.mk)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.enable.native.bridge.exec=1
# Override the default native.bridge=0 from runtime_libart.mk
# Must be in system properties so it's set before zygote reads it
PRODUCT_SYSTEM_PROPERTIES += \
    ro.dalvik.vm.native.bridge=libndk_translation.so

# ── MicroG ──

$(call inherit-product-if-exists, vendor/nux/microg/microg.mk)

# ── MicroG Default Permissions ──

PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/permissions/microg-permissions.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/default-permissions/microg-permissions.xml
