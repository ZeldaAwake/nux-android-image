#
# arm-translation.mk — Include libndk_translation prebuilt binaries
#
# Included conditionally from device.mk when WITH_ARM_TRANSLATION=true.
# Expects prebuilts downloaded via scripts/download-ndk-translation.sh.
#
# ELF files are declared in Android.bp (required by AOSP 16+).
# Non-ELF files (configs, binfmt_misc) use PRODUCT_COPY_FILES.
#

NDK_TRANSLATION_PATH := vendor/nux/arm-translation

# ── ELF prebuilts (declared in Android.bp) ──

PRODUCT_PACKAGES += \
    ndk_translation_program_runner_binfmt_misc \
    ndk_translation_program_runner_binfmt_misc_arm64 \
    nux_ndk_arm_linker \
    nux_ndk_arm_app_process \
    nux_ndk_arm64_linker64 \
    nux_ndk_arm64_app_process64 \
    nux_libndk_translation \
    nux_libndk_translation_exec_region \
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
    nux_arm64_android.hardware.renderscript@1.0 \
    nux_arm64_ld-android \
    nux_arm64_libEGL \
    nux_arm64_libGLESv1_CM \
    nux_arm64_libGLESv2 \
    nux_arm64_libGLESv3 \
    nux_arm64_libOpenMAXAL \
    nux_arm64_libOpenSLES \
    nux_arm64_libRS \
    nux_arm64_libRSCpuRef \
    nux_arm64_libRSDriver \
    nux_arm64_libRSSupport \
    nux_arm64_libRS_internal \
    nux_arm64_libaaudio \
    nux_arm64_libamidi \
    nux_arm64_libandroid \
    nux_arm64_libandroid_runtime \
    nux_arm64_libandroidicu \
    nux_arm64_libbacktrace \
    nux_arm64_libbase \
    nux_arm64_libbcinfo \
    nux_arm64_libbinder_ndk \
    nux_arm64_libblas \
    nux_arm64_libc++ \
    nux_arm64_libc \
    nux_arm64_libcamera2ndk \
    nux_arm64_libcgrouprc \
    nux_arm64_libcompiler_rt \
    nux_arm64_libcrypto \
    nux_arm64_libcutils \
    nux_arm64_libdl \
    nux_arm64_libdl_android \
    nux_arm64_libft2 \
    nux_arm64_libhidlbase \
    nux_arm64_libicu \
    nux_arm64_libicui18n \
    nux_arm64_libicuuc \
    nux_arm64_libjnigraphics \
    nux_arm64_liblog \
    nux_arm64_liblzma \
    nux_arm64_libm \
    nux_arm64_libmediandk \
    nux_arm64_libnative_bridge_vdso \
    nux_arm64_libnativehelper \
    nux_arm64_libnativewindow \
    nux_arm64_libneuralnetworks \
    nux_arm64_libpng \
    nux_arm64_libprocessgroup \
    nux_arm64_libsqlite \
    nux_arm64_libssl \
    nux_arm64_libstdc++ \
    nux_arm64_libsync \
    nux_arm64_libunwindstack \
    nux_arm64_libutils \
    nux_arm64_libutilscallstack \
    nux_arm64_libvndksupport \
    nux_arm64_libvulkan \
    nux_arm64_libwebviewchromium_plat_support \
    nux_arm64_libz \
    nux_arm_android.hardware.renderscript@1.0 \
    nux_arm_ld-android \
    nux_arm_libEGL \
    nux_arm_libGLESv1_CM \
    nux_arm_libGLESv2 \
    nux_arm_libGLESv3 \
    nux_arm_libOpenMAXAL \
    nux_arm_libOpenSLES \
    nux_arm_libRS \
    nux_arm_libRSCpuRef \
    nux_arm_libRSDriver \
    nux_arm_libRSSupport \
    nux_arm_libRS_internal \
    nux_arm_libaaudio \
    nux_arm_libamidi \
    nux_arm_libandroid \
    nux_arm_libandroid_runtime \
    nux_arm_libandroidicu \
    nux_arm_libbacktrace \
    nux_arm_libbase \
    nux_arm_libbcinfo \
    nux_arm_libbinder_ndk \
    nux_arm_libblas \
    nux_arm_libc++ \
    nux_arm_libc \
    nux_arm_libcamera2ndk \
    nux_arm_libcgrouprc \
    nux_arm_libcompiler_rt \
    nux_arm_libcrypto \
    nux_arm_libcutils \
    nux_arm_libdl \
    nux_arm_libdl_android \
    nux_arm_libft2 \
    nux_arm_libhidlbase \
    nux_arm_libicu \
    nux_arm_libicui18n \
    nux_arm_libicuuc \
    nux_arm_libjnigraphics \
    nux_arm_liblog \
    nux_arm_liblzma \
    nux_arm_libm \
    nux_arm_libmediandk \
    nux_arm_libnative_bridge_vdso \
    nux_arm_libnativehelper \
    nux_arm_libnativewindow \
    nux_arm_libneuralnetworks \
    nux_arm_libpng \
    nux_arm_libprocessgroup \
    nux_arm_libsqlite \
    nux_arm_libssl \
    nux_arm_libstdc++ \
    nux_arm_libsync \
    nux_arm_libunwindstack \
    nux_arm_libutils \
    nux_arm_libutilscallstack \
    nux_arm_libvndksupport \
    nux_arm_libvulkan \
    nux_arm_libwebviewchromium_plat_support \
    nux_arm_libz

# ── Non-ELF config files ──

# Copy libndk_translation.so to /system/lib64 so the runtime can find it
# (the linker default namespace only searches /system/${LIB})
PRODUCT_COPY_FILES += \
    $(NDK_TRANSLATION_PATH)/prebuilts/lib64/libndk_translation.so:$(TARGET_COPY_OUT_SYSTEM)/lib64/libndk_translation.so

PRODUCT_COPY_FILES += \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/init/ndk_translation.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/ndk_translation.rc \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/ld.config.arm.txt:$(TARGET_COPY_OUT_VENDOR)/etc/ld.config.arm.txt \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/ld.config.arm64.txt:$(TARGET_COPY_OUT_VENDOR)/etc/ld.config.arm64.txt \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/cpuinfo.arm.txt:$(TARGET_COPY_OUT_VENDOR)/etc/cpuinfo.arm.txt \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/cpuinfo.arm64.txt:$(TARGET_COPY_OUT_VENDOR)/etc/cpuinfo.arm64.txt \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/binfmt_misc/arm_exe:$(TARGET_COPY_OUT_VENDOR)/etc/binfmt_misc/arm_exe \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/binfmt_misc/arm_dyn:$(TARGET_COPY_OUT_VENDOR)/etc/binfmt_misc/arm_dyn \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/binfmt_misc/arm64_exe:$(TARGET_COPY_OUT_VENDOR)/etc/binfmt_misc/arm64_exe \
    $(NDK_TRANSLATION_PATH)/prebuilts/etc/binfmt_misc/arm64_dyn:$(TARGET_COPY_OUT_VENDOR)/etc/binfmt_misc/arm64_dyn

# ── System properties ──
# Note: 64-bit only — no 32-bit ABIs to avoid needing zygote_secondary
# ndk_translation.version must be in system (not vendor) to avoid SELinux denial

PRODUCT_PROPERTY_OVERRIDES += \
    ro.product.cpu.abilist=x86_64,arm64-v8a \
    ro.product.cpu.abilist32= \
    ro.product.cpu.abilist64=x86_64,arm64-v8a \
    ro.dalvik.vm.isa.arm64=x86_64 \
    ro.vendor.enable.native.bridge.exec=1 \
    ro.vendor.enable.native.bridge.exec64=1

PRODUCT_SYSTEM_PROPERTIES += \
    ro.ndk_translation.version=0.2.3
