#
# nux_emulator.mk — Nux Emulator product definition
#
# Inherits from Cuttlefish (Google's crosvm-native virtual device)
# with Nux customizations on top.
#

# Inherit everything from Cuttlefish x86_64 phone
$(call inherit-product, device/google/cuttlefish/vsoc_x86_64/phone/aosp_cf.mk)

# Disable AVB verification (vendor image changes break hash checks)
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 2

# ── Nux Identity ──

PRODUCT_NAME := nux_emulator
PRODUCT_DEVICE := vsoc_x86_64
PRODUCT_BRAND := nux
PRODUCT_MODEL := Nux Emulator
PRODUCT_MANUFACTURER := Nux

# ── Nux Customizations ──

# Disable setup wizard
PRODUCT_PROPERTY_OVERRIDES += \
    ro.setupwizard.mode=DISABLED \
    ro.setupwizard.wifi_required=false

# ADB enabled by default
PRODUCT_PROPERTY_OVERRIDES += \
    ro.adb.secure=0 \
    persist.sys.usb.config=adb \
    ro.debuggable=1 \
    service.adb.root=1

# Performance defaults
PRODUCT_PROPERTY_OVERRIDES += \
    persist.sys.animator_duration_scale=0.5 \
    persist.sys.transition_animation_scale=0.5 \
    persist.sys.window_animation_scale=0.5 \
    settings.screen_off_timeout=1800000 \
    settings.stay_on_while_plugged_in=3

# Version stamping
PRODUCT_PROPERTY_OVERRIDES += \
    ro.nux.image.version=$(NUX_IMAGE_VERSION)

# ── ARM Translation (conditional) ──

ifeq ($(WITH_ARM_TRANSLATION),true)
$(call inherit-product-if-exists, vendor/nux/arm-translation/arm-translation.mk)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.dalvik.vm.native.bridge=libndk_translation.so \
    ro.enable.native.bridge.exec=1
else
PRODUCT_PROPERTY_OVERRIDES += \
    ro.dalvik.vm.native.bridge=0
endif

# ── MicroG ──

$(call inherit-product-if-exists, vendor/nux/microg/microg.mk)
