# libndk_translation Prebuilt Libraries

This directory holds the prebuilt libndk_translation binaries for ARM → x86 binary translation.

## Obtaining the Libraries

libndk_translation is not open-source. You can obtain it from:

1. **Waydroid** (recommended): Extract from Waydroid's system image
   ```bash
   # Download Waydroid system image
   wget https://sourceforge.net/projects/waydroid/files/images/system/lineage/waydroid_x86_64/
   
   # Mount and extract
   mkdir -p /tmp/waydroid_mount
   sudo mount -o loop system.img /tmp/waydroid_mount
   cp /tmp/waydroid_mount/system/lib/arm/* lib/
   cp /tmp/waydroid_mount/system/lib64/arm64/* lib64/
   sudo umount /tmp/waydroid_mount
   ```

2. **Google's Android Emulator**: Extract from the emulator system image

## Directory Structure

```
arm-translation/
├── Android.mk
├── arm-translation.mk
├── README.md
├── lib/                    # 32-bit ARM libraries
│   └── libndk_translation.so
└── lib64/                  # 64-bit ARM64 libraries
    └── libndk_translation.so
```

## License

libndk_translation is proprietary software by Google. It is NOT included in this repository.
Users must obtain it themselves. The build flag `WITH_ARM_TRANSLATION` controls inclusion.
