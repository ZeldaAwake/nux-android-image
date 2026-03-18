#!/usr/bin/env bash
#
# Launch Nux Emulator with native display window
#
# Uses launch_cvd (crosvm backend) + scrcpy (native low-latency display)
#
# Stop: Ctrl+C
#
set -euo pipefail

AOSP_ROOT=/build2/nux-emulator/nux-android-image/aosp
PRODUCT_OUT=$AOSP_ROOT/out/target/product/vsoc_x86_64
HOST_OUT=$AOSP_ROOT/out/host/linux-x86
HOME_DIR=/tmp/nux-cf

# Clean previous instance
sudo pkill -9 -f "launch_cvd|run_cvd|crosvm|process_restarter|secure_env|log_tee|netsimd|wmediumd|webrtc|webRTC|casimir|modem_sim|scrcpy" 2>/dev/null || true
sleep 2
sudo rm -rf "$HOME_DIR/cuttlefish" /tmp/cf_avd_0 /tmp/cf_env_0
mkdir -p "$HOME_DIR"

cleanup() {
    echo ""
    echo "Stopping Nux Emulator..."
    kill "$SCRCPY_PID" 2>/dev/null || true
    sudo pkill -9 -f "launch_cvd|run_cvd|crosvm|process_restarter|secure_env|log_tee|netsimd|wmediumd|webrtc|webRTC|casimir|modem_sim" 2>/dev/null || true
    exit 0
}
trap cleanup INT TERM

echo "Starting Nux Emulator..."
echo ""

# Auto-detect GPU and set environment
if lspci | grep -qi "nvidia"; then
    echo "  GPU: NVIDIA detected — using Mesa Zink (GL→Vulkan→GPU)"
    export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json
    export MESA_LOADER_DRIVER_OVERRIDE=zink
elif lspci | grep -qi "amd.*radeon\|advanced micro"; then
    echo "  GPU: AMD detected — using native Mesa"
elif lspci | grep -qi "intel.*graphics\|intel.*iris"; then
    echo "  GPU: Intel detected — using native Mesa"
else
    echo "  GPU: Unknown — using software rendering"
fi

# Start crosvm VM via launch_cvd in background (webRTC enabled for Wayland socket)
DISPLAY=${DISPLAY:-:0} HOME=$HOME_DIR \
ANDROID_PRODUCT_OUT=$PRODUCT_OUT ANDROID_HOST_OUT=$HOST_OUT \
sudo -E $HOST_OUT/bin/launch_cvd \
    --daemon=false \
    --gpu_mode=gfxstream \
    --cpus=4 \
    --memory_mb=4096 \
    --report_anonymous_usage_stats=n \
    --enable_sandbox=false \
    --netsim=false \
    2>/dev/null &
LAUNCH_PID=$!

# Wait for ADB to become available
echo "Waiting for Android to boot..."
for i in $(seq 1 90); do
    if adb connect 127.0.0.1:6520 2>&1 | grep -q "connected"; then
        BOOT=$(adb -s 127.0.0.1:6520 shell getprop sys.boot_completed 2>/dev/null || echo "")
        if [[ "$BOOT" == "1" ]]; then
            echo ""
            echo "Android booted!"
            break
        fi
    fi
    sleep 2
    printf "."
done
echo ""

# Launch scrcpy for native display (retry up to 5 times)
echo "Opening display window..."
sleep 5  # Give ADB time to stabilize after boot

for attempt in $(seq 1 5); do
    adb connect 127.0.0.1:6520 2>/dev/null
    sleep 2
    DISPLAY=${DISPLAY:-:0} scrcpy \
        --serial 127.0.0.1:6520 \
        --window-title "Nux Emulator" \
        --window-width 540 \
        --window-height 960 \
        --no-audio \
        --stay-awake \
        --show-touches &
    SCRCPY_PID=$!
    sleep 3
    if kill -0 "$SCRCPY_PID" 2>/dev/null; then
        echo ""
        echo "  Nux Emulator is running!"
        echo "  ADB: adb -s 127.0.0.1:6520 shell"
        echo "  Stop: Ctrl+C"
        echo ""
        wait $SCRCPY_PID
        cleanup
        break
    fi
    echo "  scrcpy attempt $attempt failed, retrying..."
    sleep 5
done

# If scrcpy never connected, keep VM running for ADB access
echo ""
echo "  Display failed but VM is running."
echo "  ADB: adb connect 127.0.0.1:6520"
echo "  WebRTC: https://localhost:8443"
echo "  Stop: Ctrl+C"
echo ""
wait $LAUNCH_PID
