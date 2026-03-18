#!/usr/bin/env bash
#
# Download libndk_translation prebuilt binaries for ARM app compatibility.
#
# Source: supremegamers/vendor_google_proprietary_ndk_translation-prebuilt
# (Same source used by the Waydroid community)
#
# These are proprietary Google binaries extracted from Chromebook firmware.
# They are NOT included in the git repository — users run this script to fetch them.
#
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log()  { echo -e "${GREEN}[NDK]${NC} $*"; }
warn() { echo -e "${YELLOW}[NDK]${NC} $*"; }
err()  { echo -e "${RED}[NDK]${NC} $*" >&2; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DEST_DIR="$REPO_ROOT/vendor/nux/arm-translation"

# Android 13 prebuilt (best compatibility with modern AOSP)
NDK_COMMIT="68734c52556d3d7a6db34c603dd9276915c29f2f"
NDK_REPO="supremegamers/vendor_google_proprietary_ndk_translation-prebuilt"
NDK_URL="https://github.com/${NDK_REPO}/archive/${NDK_COMMIT}.zip"
NDK_MD5="0b2207c490fcb400aa5c87fcf0d52d38"

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

# ── Check if already downloaded ──

if [[ -f "$DEST_DIR/prebuilts/lib64/libndk_translation.so" && \
      -f "$DEST_DIR/prebuilts/lib/libndk_translation.so" ]]; then
    log "libndk_translation already present at $DEST_DIR/prebuilts/"
    log "To re-download, remove $DEST_DIR/prebuilts/ first."
    exit 0
fi

# ── Download ──

log "Downloading libndk_translation..."
log "Source: github.com/${NDK_REPO}"
log "Commit: ${NDK_COMMIT:0:12}..."

ZIP_FILE="$TMPDIR/ndk_translation.zip"
curl -L --progress-bar -o "$ZIP_FILE" "$NDK_URL"

# ── Verify checksum ──

log "Verifying checksum..."
ACTUAL_MD5="$(md5sum "$ZIP_FILE" | cut -d' ' -f1)"
if [[ "$ACTUAL_MD5" != "$NDK_MD5" ]]; then
    err "Checksum mismatch!"
    err "  Expected: $NDK_MD5"
    err "  Got:      $ACTUAL_MD5"
    err "The download may be corrupted or the source has changed."
    exit 1
fi
log "Checksum OK"

# ── Extract ──

log "Extracting..."
EXTRACT_DIR="$TMPDIR/extracted"
mkdir -p "$EXTRACT_DIR"
unzip -q "$ZIP_FILE" -d "$EXTRACT_DIR"

SRC_DIR="$EXTRACT_DIR/vendor_google_proprietary_ndk_translation-prebuilt-${NDK_COMMIT}"

if [[ ! -d "$SRC_DIR/prebuilts" ]]; then
    err "Unexpected archive structure — missing prebuilts/ directory"
    ls -la "$SRC_DIR"
    exit 1
fi

# ── Install ──

log "Installing to $DEST_DIR ..."

# Copy the prebuilts directory (contains bin/, lib/, lib64/, etc/)
rm -rf "$DEST_DIR/prebuilts"
cp -r "$SRC_DIR/prebuilts" "$DEST_DIR/prebuilts"

# Copy the board makefile
if [[ -f "$SRC_DIR/board/native_bridge_arm_on_x86.mk" ]]; then
    mkdir -p "$DEST_DIR/board"
    cp "$SRC_DIR/board/native_bridge_arm_on_x86.mk" "$DEST_DIR/board/"
fi

# ── Verify ──

REQUIRED_FILES=(
    "prebuilts/lib64/libndk_translation.so"
    "prebuilts/lib64/arm64/libndk_translation.so"
    "prebuilts/lib/libndk_translation.so"
    "prebuilts/lib/arm/libndk_translation.so"
    "prebuilts/bin/ndk_translation_program_runner_binfmt_misc"
    "prebuilts/bin/ndk_translation_program_runner_binfmt_misc_arm64"
    "prebuilts/etc/init/ndk_translation.rc"
)

ALL_OK=true
for f in "${REQUIRED_FILES[@]}"; do
    if [[ -f "$DEST_DIR/$f" ]]; then
        log "  ✓ $f"
    else
        err "  ✗ $f (MISSING)"
        ALL_OK=false
    fi
done

if [[ "$ALL_OK" == "true" ]]; then
    echo ""
    log "libndk_translation installed successfully!"
    log "Location: $DEST_DIR/prebuilts/"
    echo ""
    log "File count: $(find "$DEST_DIR/prebuilts" -type f | wc -l) files"
    log "Total size: $(du -sh "$DEST_DIR/prebuilts" | cut -f1)"
    echo ""
    log "To include in the Android image build:"
    log "  ./scripts/build.sh --version YYYY.MM.patch --with-arm-translation"
else
    err "Some files are missing. The archive structure may have changed."
    exit 1
fi
