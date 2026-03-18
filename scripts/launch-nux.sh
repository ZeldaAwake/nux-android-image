#!/usr/bin/env bash
#
# Launch Nux Emulator
#
# Uses launch_cvd (crosvm backend) with GPU acceleration
# Display: WebRTC at https://localhost:8443
# ADB: adb connect 127.0.0.1:6520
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
    sudo pkill -9 -f "launch_cvd|run_cvd|crosvm|process_restarter|secure_env|log_tee|netsimd|wmediumd|webrtc|webRTC|casimir|modem_sim" 2>/dev/null || true
    exit 0
}
trap cleanup INT TERM

echo "Starting Nux Emulator..."
echo ""

# ── GPU auto-detection ──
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

# ── Network setup ──
# Create TAP devices if they don't exist
for tap in cvd-mtap-01 cvd-etap-01 cvd-wtap-01; do
    if ! ip link show "$tap" &>/dev/null; then
        sudo ip tuntap add dev "$tap" mode tap user "$USER"
    fi
    sudo ip link set "$tap" up
done

# Set gateway IP on OpenWrt WAN TAP
sudo ip addr add 192.168.96.1/24 dev cvd-wtap-01 2>/dev/null || true

# Enable IP forwarding
sudo sysctl -qw net.ipv4.ip_forward=1

# NAT for Cuttlefish subnets
MAIN_IF=$(ip route | grep default | awk '{print $5}' | head -1)
for subnet in 192.168.96.0/24 192.168.99.0/24; do
    sudo iptables -t nat -C POSTROUTING -s "$subnet" -o "$MAIN_IF" -j MASQUERADE 2>/dev/null || \
    sudo iptables -t nat -A POSTROUTING -s "$subnet" -o "$MAIN_IF" -j MASQUERADE
done

# nftables forwarding rules (Arch Linux uses nftables)
if sudo nft list ruleset 2>/dev/null | grep -q "inet filter"; then
    sudo nft add rule inet filter forward iifname "cvd-*" accept 2>/dev/null || true
    sudo nft add rule inet filter forward oifname "cvd-*" ct state established,related accept 2>/dev/null || true
fi

echo "  Network: configured (NAT via $MAIN_IF)"

# ── Launch crosvm VM ──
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

# ── Wait for boot ──
echo "Waiting for Android to boot..."
BOOTED=false
for i in $(seq 1 120); do
    if adb connect 127.0.0.1:6520 2>&1 | grep -q "connected"; then
        BOOT=$(adb -s 127.0.0.1:6520 shell getprop sys.boot_completed 2>/dev/null || echo "")
        if [[ "$BOOT" == "1" ]]; then
            echo ""
            echo "Android booted!"
            BOOTED=true
            break
        fi
    fi
    sleep 2
    printf "."
done
echo ""

# ── Enable WiFi ──
if [[ "$BOOTED" == "true" ]]; then
    adb -s 127.0.0.1:6520 shell cmd wifi set-wifi-enabled enabled 2>/dev/null || true
    sleep 3
    adb -s 127.0.0.1:6520 shell cmd wifi connect-network VirtWifi open 2>/dev/null || true
    sleep 5
    echo "  WiFi: connected to VirtWifi"
fi

echo ""
echo "  Nux Emulator is running!"
echo "  Display: https://localhost:8443"
echo "  ADB:     adb -s 127.0.0.1:6520 shell"
echo "  Stop:    Ctrl+C"
echo ""

wait $LAUNCH_PID
