#!/usr/bin/env bash
#
# Boot Nux Android image with QEMU (verified working display)
#
set -euo pipefail

AOSP_OUT=/build2/nux-emulator/nux-android-image/aosp/out/target/product/emu64x
RUNTIME_DIR="/tmp/nux-test"

mkdir -p "$RUNTIME_DIR"

# Create userdata if needed
if [[ ! -f "$RUNTIME_DIR/userdata.img" ]]; then
    echo "Copying userdata image..."
    cp "$AOSP_OUT/userdata.img" "$RUNTIME_DIR/userdata.img"
fi

# Create metadata partition
if [[ ! -f "$RUNTIME_DIR/metadata.img" ]]; then
    echo "Creating metadata image..."
    truncate -s 64M "$RUNTIME_DIR/metadata.img"
    mkfs.ext4 -q -L metadata "$RUNTIME_DIR/metadata.img"
fi

# Build combined initrd if needed
COMBINED_INITRD="$RUNTIME_DIR/combined_initrd.img"
if [[ ! -f "$COMBINED_INITRD" ]]; then
    echo "Building combined initrd..."
    INITRD_WORK="$RUNTIME_DIR/initrd_work"
    rm -rf "$INITRD_WORK"
    mkdir -p "$INITRD_WORK"
    cd "$INITRD_WORK"

    lz4 -dc "$AOSP_OUT/ramdisk.img" 2>/dev/null | cpio -id 2>/dev/null || true
    lz4 -dc "$AOSP_OUT/obj/PACKAGING/vendor_boot_intermediates/vendor_ramdisk.cpio.lz4" 2>/dev/null | cpio -id 2>/dev/null || true

    cat > "$INITRD_WORK/first_stage_ramdisk/fstab.ranchu" << 'FSTAB'
/dev/block/vda       /system       ext4    ro,barrier=1                         wait,first_stage_mount
/dev/block/vdb       /vendor       ext4    ro,barrier=1                         wait,first_stage_mount
/dev/block/vdc       /data         ext4    noatime,nosuid,nodev,errors=panic    wait,check,quota,formattable
/dev/block/vdd       /metadata     ext4    noatime,nosuid,nodev                 wait,formattable,first_stage_mount
/dev/block/vde       /product      ext4    ro,barrier=1                         wait,first_stage_mount
/dev/block/vdf       /system_ext   ext4    ro,barrier=1                         wait,first_stage_mount
/dev/block/vdg       /system_dlkm  erofs   ro                                   wait,first_stage_mount
FSTAB

    find . | cpio -o -H newc 2>/dev/null | lz4 -l > "$COMBINED_INITRD" || true
    cd /
fi

echo "Starting Nux Emulator (QEMU)..."
echo "  Kernel:   $AOSP_OUT/kernel-ranchu"
echo "  vda: system  vdb: vendor  vdc: data  vdd: metadata  vde: product  vdf: system_ext  vdg: system_dlkm"
echo ""

qemu-system-x86_64 \
    -enable-kvm \
    -m 4096 \
    -smp 4 \
    -cpu host \
    -kernel "$AOSP_OUT/kernel-ranchu" \
    -initrd "$RUNTIME_DIR/combined_initrd_gz.img" \
    -drive file="$AOSP_OUT/system.img",format=raw,if=virtio,readonly=on \
    -drive file=/tmp/nux-test/vendor-patched.img,format=raw,if=virtio,readonly=on \
    -drive file="$RUNTIME_DIR/userdata.img",format=raw,if=virtio \
    -drive file="$RUNTIME_DIR/metadata.img",format=raw,if=virtio \
    -drive file="$AOSP_OUT/product.img",format=raw,if=virtio,readonly=on \
    -drive file="$AOSP_OUT/system_ext.img",format=raw,if=virtio,readonly=on \
    -drive file="$AOSP_OUT/system_dlkm.img",format=raw,if=virtio,readonly=on \
    -device virtio-gpu-pci \
    -display gtk \
    -append "console=ttyS0 earlycon=uart8250,io,0x3f8 androidboot.hardware=ranchu androidboot.selinux=permissive androidboot.force_normal_boot=1 printk.devkmsg=on loglevel=7" \
    -serial stdio \
    -no-reboot
