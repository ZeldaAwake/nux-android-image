#
# arm-translation.mk — Include libndk_translation prebuilt binaries
#
# ELF files are declared in Android.bp (required by AOSP 16+).
# Non-ELF files (configs, binfmt_misc) use PRODUCT_COPY_FILES.
# AOSP native_bridge_support builds guest libs, app_process, linker from source.
#

NDK_TRANSLATION_PATH := vendor/nux/arm-translation

# ── AOSP native bridge guest support (builds app_process, linker, vdso, system libs) ──

$(call inherit-product, frameworks/libs/native_bridge_support/native_bridge_support.mk)
PRODUCT_PACKAGES += $(NATIVE_BRIDGE_PRODUCT_PACKAGES)

# ── ndk_translation-specific prebuilts (declared in Android.bp) ──

PRODUCT_PACKAGES += \
    nux_libndk_translation \
    nux_libndk_translation_proxy_libEGL \
    nux_libndk_translation_proxy_libGLESv1_CM \
    nux_libndk_translation_proxy_libGLESv2 \
    nux_libndk_translation_proxy_libGLESv3 \
    nux_libndk_translation_proxy_libOpenMAXAL \
    nux_libndk_translation_proxy_libOpenSLES \
    nux_libndk_translation_proxy_libaaudio \
    nux_libndk_translation_proxy_libamidi \
    nux_libndk_translation_proxy_libandroid \
    nux_libndk_translation_proxy_libandroid_runtime \
    nux_libndk_translation_proxy_libbinder_ndk \
    nux_libndk_translation_proxy_libc \
    nux_libndk_translation_proxy_libcamera2ndk \
    nux_libndk_translation_proxy_libjnigraphics \
    nux_libndk_translation_proxy_libmediandk \
    nux_libndk_translation_proxy_libnativehelper \
    nux_libndk_translation_proxy_libnativewindow \
    nux_libndk_translation_proxy_libneuralnetworks \
    nux_libndk_translation_proxy_libvulkan \
    nux_libndk_translation_proxy_libwebviewchromium_plat_support \
    nux_ndk_translation_program_runner_binfmt_misc \
    nux_ndk_translation_program_runner_binfmt_misc_arm64 \
    libberberis_exec_region

# ── Non-ELF config files ──

PRODUCT_COPY_FILES += \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/init/ndk_translation.rc:$(TARGET_COPY_OUT_SYSTEM)/etc/init/ndk_translation.rc \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/ld.config.arm.txt:$(TARGET_COPY_OUT_SYSTEM)/etc/ld.config.arm.txt \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/ld.config.arm64.txt:$(TARGET_COPY_OUT_SYSTEM)/etc/ld.config.arm64.txt \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/cpuinfo.arm.txt:$(TARGET_COPY_OUT_SYSTEM)/etc/berberis/cpuinfo.arm.txt \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/cpuinfo.arm64.txt:$(TARGET_COPY_OUT_SYSTEM)/etc/berberis/cpuinfo.arm64.txt \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/binfmt_misc/arm_exe:$(TARGET_COPY_OUT_SYSTEM)/etc/binfmt_misc/arm_exe \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/binfmt_misc/arm_dyn:$(TARGET_COPY_OUT_SYSTEM)/etc/binfmt_misc/arm_dyn \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/binfmt_misc/arm64_exe:$(TARGET_COPY_OUT_SYSTEM)/etc/binfmt_misc/arm64_exe \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/binfmt_misc/arm64_dyn:$(TARGET_COPY_OUT_SYSTEM)/etc/binfmt_misc/arm64_dyn

# ── System properties ──

PRODUCT_PROPERTY_OVERRIDES += \
    ro.product.cpu.abilist=x86_64,arm64-v8a \
    ro.product.cpu.abilist32= \
    ro.product.cpu.abilist64=x86_64,arm64-v8a \
    ro.dalvik.vm.isa.arm64=x86_64 \
    ro.vendor.enable.native.bridge.exec=1 \
    ro.vendor.enable.native.bridge.exec64=1

PRODUCT_SYSTEM_PROPERTIES += \
    ro.ndk_translation.version=0.2.3
