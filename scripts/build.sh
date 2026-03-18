#!/usr/bin/env bash
#
# Nux Android Image Build Script
#
# Builds AOSP 16 (x86_64) system images for the Nux Emulator.
#
# Usage: ./scripts/build.sh --version YYYY.MM.patch [options]
#
set -euo pipefail

# ── Defaults ──

VERSION=""
VARIANT="userdebug"
WITH_ARM_TRANSLATION=false
JOBS="$(nproc)"
SKIP_SYNC=false
OUTPUT_DIR="./out/images"
AOSP_DIR="./aosp"
AOSP_BRANCH="android-16.0.0_r1"
NUX_DEVICE="nux_emulator"
LUNCH_TARGET=""

# ── Colors ──

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

log()   { echo -e "${GREEN}[NUX]${NC} $*"; }
warn()  { echo -e "${YELLOW}[NUX]${NC} $*"; }
error() { echo -e "${RED}[NUX]${NC} $*" >&2; }

# ── Usage ──

usage() {
    cat <<EOF
Nux Android Image Builder

Usage: $(basename "$0") --version VERSION [options]

Required:
  --version VERSION       Version string (e.g., 2026.03.1)

Options:
  --variant VARIANT       Build variant: userdebug (default) or user
  --with-arm-translation  Include libndk_translation for ARM app support
  --jobs N                Parallel build jobs (default: $(nproc))
  --skip-sync             Skip repo init/sync (use existing AOSP source)
  --output DIR            Output directory (default: ./out/images)
  --aosp-dir DIR          AOSP source directory (default: ./aosp)
  --help                  Show this help message

Examples:
  $(basename "$0") --version 2026.03.1
  $(basename "$0") --version 2026.03.1 --with-arm-translation --jobs 16
  $(basename "$0") --version 2026.03.1 --skip-sync --variant user
EOF
    exit 0
}

# ── Argument Parsing ──

while [[ $# -gt 0 ]]; do
    case "$1" in
        --version)
            VERSION="$2"; shift 2 ;;
        --variant)
            VARIANT="$2"; shift 2 ;;
        --with-arm-translation)
            WITH_ARM_TRANSLATION=true; shift ;;
        --jobs)
            JOBS="$2"; shift 2 ;;
        --skip-sync)
            SKIP_SYNC=true; shift ;;
        --output)
            OUTPUT_DIR="$2"; shift 2 ;;
        --aosp-dir)
            AOSP_DIR="$2"; shift 2 ;;
        --help|-h)
            usage ;;
        *)
            error "Unknown option: $1"
            usage ;;
    esac
done

# ── Validation ──

if [[ -z "$VERSION" ]]; then
    error "Version is required. Use --version YYYY.MM.patch"
    exit 1
fi

if [[ ! "$VERSION" =~ ^[0-9]{4}\.[0-9]{2}\.[0-9]+$ ]]; then
    error "Invalid version format: $VERSION (expected YYYY.MM.patch)"
    exit 1
fi

if [[ "$VARIANT" != "userdebug" && "$VARIANT" != "user" ]]; then
    error "Invalid variant: $VARIANT (expected userdebug or user)"
    exit 1
fi

LUNCH_TARGET="${NUX_DEVICE}-${VARIANT}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

log "Nux Android Image Builder"
log "Version:          $VERSION"
log "Variant:          $VARIANT"
log "ARM Translation:  $WITH_ARM_TRANSLATION"
log "Jobs:             $JOBS"
log "AOSP Dir:         $AOSP_DIR"
log "Output Dir:       $OUTPUT_DIR"
echo ""

# ── Step 1: Repo Init & Sync ──

if [[ "$SKIP_SYNC" == "false" ]]; then
    log "Step 1: Initializing AOSP source tree..."
    mkdir -p "$AOSP_DIR"
    cd "$AOSP_DIR"

    if [[ ! -d ".repo" ]]; then
        log "Running repo init for $AOSP_BRANCH..."
        repo init \
            -u https://android.googlesource.com/platform/manifest \
            -b "$AOSP_BRANCH" \
            --depth=1 \
            --partial-clone
    fi

    # Apply Nux manifest overlay
    mkdir -p .repo/local_manifests
    cp "$REPO_ROOT/manifests/nux_overlay.xml" .repo/local_manifests/

    log "Running repo sync (this may take a while)..."
    repo sync -c -j"$JOBS" --no-tags --no-clone-bundle --optimized-fetch
    cd "$REPO_ROOT"
else
    log "Step 1: Skipping repo sync (--skip-sync)"
fi

# ── Step 2: Link Device Tree & Vendor ──

log "Step 2: Linking Nux device tree and vendor into AOSP..."

# Symlink device tree
mkdir -p "$AOSP_DIR/device/nux"
ln -sfn "$REPO_ROOT/device/nux/emulator" "$AOSP_DIR/device/nux/emulator"

# Symlink vendor
mkdir -p "$AOSP_DIR/vendor/nux"
for dir in arm-translation microg; do
    if [[ -d "$REPO_ROOT/vendor/nux/$dir" ]]; then
        ln -sfn "$REPO_ROOT/vendor/nux/$dir" "$AOSP_DIR/vendor/nux/$dir"
    fi
done

# ── Step 3: Apply Patches ──

log "Step 3: Applying patches..."

# Signature spoofing patch for MicroG
SPOOF_PATCH="$REPO_ROOT/patches/frameworks_base_signature_spoofing.patch"
if [[ -f "$SPOOF_PATCH" ]]; then
    cd "$AOSP_DIR/frameworks/base"
    if ! git am --check "$SPOOF_PATCH" 2>/dev/null; then
        warn "Signature spoofing patch already applied or conflicts — skipping"
    else
        git am "$SPOOF_PATCH"
        log "Applied signature spoofing patch"
    fi
    cd "$REPO_ROOT"
fi

# ── Step 4: Set Build Properties ──

log "Step 4: Setting build properties..."

export NUX_IMAGE_VERSION="$VERSION"
export WITH_ARM_TRANSLATION

# ── Step 5: Build ──

log "Step 5: Building Android images..."
cd "$AOSP_DIR"

# Source envsetup
# shellcheck disable=SC1091
source build/envsetup.sh

# Select lunch target
lunch "$LUNCH_TARGET"

# Build system images
make -j"$JOBS" systemimage vendorimage bootimage userdataimage

cd "$REPO_ROOT"

# ── Step 6: Collect Artifacts ──

log "Step 6: Collecting artifacts..."

mkdir -p "$OUTPUT_DIR"

AOSP_OUT="$AOSP_DIR/out/target/product/nux_emulator"

for img in boot system vendor userdata; do
    src="$AOSP_OUT/${img}.img"
    dst="$OUTPUT_DIR/nux-${img}-${VERSION}.img"
    if [[ -f "$src" ]]; then
        cp "$src" "$dst"
        log "  Copied: $(basename "$dst")"
    else
        error "  Missing: ${img}.img"
    fi
done

# ── Step 7: Generate Checksums ──

log "Step 7: Generating checksums..."
cd "$OUTPUT_DIR"
sha256sum nux-*-"${VERSION}".img > SHA256SUMS
log "  Generated SHA256SUMS"
cd "$REPO_ROOT"

# ── Done ──

echo ""
log "Build complete!"
log "Artifacts in: $OUTPUT_DIR"
echo ""
ls -lh "$OUTPUT_DIR"/nux-*-"${VERSION}".img 2>/dev/null || true
echo ""
log "Verify checksums: cd $OUTPUT_DIR && sha256sum -c SHA256SUMS"
