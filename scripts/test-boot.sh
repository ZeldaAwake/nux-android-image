#!/usr/bin/env bash
#
# Test boot Nux Android image with crosvm
#
# Uses GKI 6.12 kernel (has virtio-gpu) instead of kernel-ranchu (goldfish pipes only).
# The goldfish-built system/vendor images work fine — only the kernel needs to be different.
#
set -euo pipefail

CROSVM=/build2/nux-emulator/crosvm/target/release/crosvm
AOSP_OUT=/build2/nux-emulator/nux-android-image/aosp/out/target/product/emu64x
AOSP_ROOT=/build2/nux-emulator/nux-android-image/aosp
RUNTIME_DIR="/tmp/nux-test"

# GKI 6.12 kernel and modules (virtio-gpu compatible)
GKI_KERNEL="$AOSP_ROOT/kernel/prebuilts/6.12/x86_64/kernel-6.12"
GKI_MODULES="$AOSP_ROOT/kernel/prebuilts/6.12/x86_64"
VIRT_MODULES="$AOSP_ROOT/kernel/prebuilts/common-modules/virtual-device/6.12/x86-64"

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

# Build combined initrd: base ramdisk + GKI 6.12 virtio modules + patched fstab
echo "Building combined initrd with GKI 6.12 modules..."
INITRD_WORK="$RUNTIME_DIR/initrd_work"
rm -rf "$INITRD_WORK"
mkdir -p "$INITRD_WORK"
cd "$INITRD_WORK"

# Extract base ramdisk (LZ4)
lz4 -dc "$AOSP_OUT/ramdisk.img" 2>/dev/null | cpio -id 2>/dev/null || true

# Add GKI 6.12 virtio modules (NOT goldfish modules)
mkdir -p lib/modules

# Core virtio transport (from kernel prebuilts)
for mod in virtio_blk.ko virtio_pci.ko virtio_pci_modern_dev.ko virtio_pci_legacy_dev.ko \
           virtio_balloon.ko virtio_console.ko; do
    cp "$GKI_MODULES/$mod" lib/modules/
done

# Virtual device modules (GPU, input, net, sound)
for mod in virtio_dma_buf.ko virtio-gpu.ko virtio_input.ko virtio_net.ko \
           virtio-rng.ko virtio_snd.ko failover.ko net_failover.ko nd_virtio.ko; do
    cp "$VIRT_MODULES/$mod" lib/modules/
done

# Module load order and dependencies
cat > lib/modules/modules.dep << 'MODDEP'
virtio_pci_modern_dev.ko:
virtio_pci_legacy_dev.ko:
virtio_pci.ko: virtio_pci_modern_dev.ko virtio_pci_legacy_dev.ko
virtio_blk.ko:
virtio_console.ko:
virtio_balloon.ko:
virtio_dma_buf.ko:
virtio-gpu.ko: virtio_dma_buf.ko
virtio_input.ko:
failover.ko:
net_failover.ko: failover.ko
virtio_net.ko: net_failover.ko failover.ko
nd_virtio.ko:
virtio-rng.ko:
virtio_snd.ko:
MODDEP

cat > lib/modules/modules.load << 'MODLOAD'
virtio_pci_modern_dev.ko
virtio_pci_legacy_dev.ko
virtio_pci.ko
virtio_blk.ko
virtio_console.ko
virtio_balloon.ko
virtio_dma_buf.ko
virtio-gpu.ko
virtio_input.ko
failover.ko
net_failover.ko
virtio_net.ko
nd_virtio.ko
virtio-rng.ko
virtio_snd.ko
MODLOAD

# Patch fstab for crosvm direct block devices
mkdir -p first_stage_ramdisk
cat > first_stage_ramdisk/fstab.ranchu << 'FSTAB'
/dev/block/vda       /system       ext4    ro,barrier=1                         wait,first_stage_mount
/dev/block/vdb       /vendor       ext4    ro,barrier=1                         wait,first_stage_mount
/dev/block/vdc       /data         ext4    noatime,nosuid,nodev,errors=panic    wait,check,quota,formattable
/dev/block/vdd       /metadata     ext4    noatime,nosuid,nodev                 wait,formattable,first_stage_mount
/dev/block/vde       /product      ext4    ro,barrier=1                         wait,first_stage_mount
/dev/block/vdf       /system_ext   ext4    ro,barrier=1                         wait,first_stage_mount
/dev/block/vdg       /system_dlkm  erofs   ro                                   wait,first_stage_mount
FSTAB

# Repack as gzip cpio (compatible with both QEMU and crosvm)
COMBINED_INITRD="$RUNTIME_DIR/combined_initrd_gz.img"
find . | cpio -o -H newc 2>/dev/null | gzip > "$COMBINED_INITRD" || true
cd /

MOD_COUNT=$(ls "$INITRD_WORK/lib/modules/"*.ko 2>/dev/null | wc -l)

echo "Starting Nux Emulator (crosvm + GKI 6.12)..."
echo "  Kernel:   $GKI_KERNEL (6.12 with virtio-gpu)"
echo "  Initrd:   $COMBINED_INITRD ($MOD_COUNT modules)"
echo "  vda: system  vdb: vendor  vdc: data  vdd: metadata  vde: product  vdf: system_ext  vdg: system_dlkm"
echo ""

# Trap Ctrl+C to cleanly stop crosvm
cleanup() {
    echo ""
    echo "Stopping VM..."
    kill "$CROSVM_PID" 2>/dev/null
    wait "$CROSVM_PID" 2>/dev/null
    exit 0
}
trap cleanup INT TERM

$CROSVM run \
    --cpus num-cores=4 \
    --mem 4096 \
    --disable-sandbox \
    --serial type=stdout,hardware=serial,console=true \
    --gpu "backend=virglrenderer" \
    --x-display "${DISPLAY:-:0}" \
    --display-window-keyboard \
    --display-window-mouse \
    --block path="$AOSP_OUT/system.img",ro=true \
    --block path="/tmp/nux-test/vendor-patched.img",ro=true \
    --block path="$RUNTIME_DIR/userdata.img" \
    --block path="$RUNTIME_DIR/metadata.img" \
    --block path="$AOSP_OUT/product.img",ro=true \
    --block path="$AOSP_OUT/system_ext.img",ro=true \
    --block path="$AOSP_OUT/system_dlkm.img",ro=true \
    --initrd "$COMBINED_INITRD" \
    -p "console=ttyS0 earlycon=uart8250,io,0x3f8 androidboot.hardware=ranchu androidboot.selinux=permissive androidboot.force_normal_boot=1 printk.devkmsg=on loglevel=4" \
    "$GKI_KERNEL" &

CROSVM_PID=$!
wait "$CROSVM_PID"
