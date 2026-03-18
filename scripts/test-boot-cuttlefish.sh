#!/usr/bin/env bash
#
# Boot Cuttlefish Android directly with crosvm (extracted from launch_cvd)
# Skips OpenWrt networking VM and webRTC — just boots Android with display
#
set -euo pipefail

CROSVM=/build2/nux-emulator/nux-android-image/aosp/out/host/linux-x86/bin/crosvm
CF_DIR=/tmp/nux-cf/cuttlefish/instances/cvd-1
AOSP_HOST=/build2/nux-emulator/nux-android-image/aosp/out/host/linux-x86
SECCOMP=$AOSP_HOST/usr/share/crosvm/x86_64-linux-gnu/seccomp
BIOS=$AOSP_HOST/etc/bootloader_x86_64/bootloader.crosvm

# Ensure launch_cvd has been run at least once to create overlay images
if [[ ! -f "$CF_DIR/overlay.img" ]]; then
    echo "ERROR: Run launch_cvd once first to create overlay images."
    echo "The overlay.img combines super.img partitions."
    exit 1
fi

echo "Starting Cuttlefish Android on crosvm..."
echo "  BIOS:     $BIOS"
echo "  Overlay:  $CF_DIR/overlay.img"
echo "  GPU:      2D backend"
echo ""

cleanup() {
    echo ""
    echo "Stopping VM..."
    kill "$CROSVM_PID" 2>/dev/null
    wait "$CROSVM_PID" 2>/dev/null
    exit 0
}
trap cleanup INT TERM

sudo $CROSVM run \
    --socket=/tmp/nux-crosvm-control.sock \
    --no-usb \
    --core-scheduling=false \
    --gpu="displays=[[mode=windowed[720,1280],dpi=[320,320],refresh-rate=60]],backend=2D,pci-address=00:02.0" \
    --x-display "${DISPLAY:-:0}" \
    --pmem=path=$CF_DIR/hwcomposer-pmem \
    --mem=4096 \
    --cpus=4 \
    --disable-sandbox \
    --block=path=$CF_DIR/overlay.img \
    --block=path=$CF_DIR/persistent_composite.img \
    --block=path=$CF_DIR/sdcard.img \
    --pmem=path=$CF_DIR/access-kregistry \
    --pstore=path=$CF_DIR/pstore,size=2097152 \
    --vsock=cid=3 \
    --serial=hardware=virtio-console,num=1,type=stdout,console=true \
    --serial=hardware=serial,num=1,type=stdout,earlycon=true \
    --pflash=$CF_DIR/pflash.img \
    --bios=$BIOS &

CROSVM_PID=$!
wait "$CROSVM_PID"
