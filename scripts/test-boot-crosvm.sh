#!/usr/bin/env bash
#
# Boot Nux Android on crosvm with custom GKI kernel (virtio built-in + fbcon)
#
set -euo pipefail

CROSVM=/build2/nux-emulator/crosvm/target/release/crosvm
CUSTOM_KERNEL=/build2/nux-emulator/nux-android-image/aosp/kernel/common/arch/x86/boot/bzImage
AOSP_OUT=/build2/nux-emulator/nux-android-image/aosp/out/target/product/emu64x
RUNTIME_DIR="/tmp/nux-test"

mkdir -p "$RUNTIME_DIR"

if [[ ! -f "$RUNTIME_DIR/userdata.img" ]]; then
    cp "$AOSP_OUT/userdata.img" "$RUNTIME_DIR/userdata.img"
fi
if [[ ! -f "$RUNTIME_DIR/metadata.img" ]]; then
    truncate -s 64M "$RUNTIME_DIR/metadata.img"
    mkfs.ext4 -q -L metadata "$RUNTIME_DIR/metadata.img"
fi

echo "Starting Nux Emulator (crosvm + custom GKI 6.12 kernel)"
echo "  Kernel: custom GKI 6.12 (virtio + fbcon built-in)"
echo "  GPU: 2d backend on X11 display ${DISPLAY:-:0}"
echo ""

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
    --gpu "backend=2d" \
    --x-display "${DISPLAY:-:0}" \
    --display-window-keyboard \
    --display-window-mouse \
    --block path="$AOSP_OUT/system.img",ro=true \
    --block path="$RUNTIME_DIR/vendor-patched.img",ro=true \
    --block path="$RUNTIME_DIR/userdata.img" \
    --block path="$RUNTIME_DIR/metadata.img" \
    --block path="$AOSP_OUT/product.img",ro=true \
    --block path="$AOSP_OUT/system_ext.img",ro=true \
    --block path="$AOSP_OUT/system_dlkm.img",ro=true \
    --initrd "$RUNTIME_DIR/combined_initrd_gz.img" \
    -p "console=tty0 console=ttyS0 androidboot.hardware=ranchu androidboot.selinux=permissive androidboot.force_normal_boot=1 androidboot.qemu=1 androidboot.qemu.gltransport=pipe androidboot.opengles.version=196610 androidboot.hardwareegl=mesa androidboot.hardware.vulkan=virtio loglevel=4" \
    "$CUSTOM_KERNEL" &

CROSVM_PID=$!
wait "$CROSVM_PID"
