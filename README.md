# Nux Android Image

Custom AOSP 16 (x86_64) system image for the Nux Emulator. Built for virtualized execution under crosvm with KVM acceleration and gfxstream GPU passthrough.

## Output Artifacts

| File | Description |
|------|-------------|
| `boot.img` | Kernel + ramdisk with virtio drivers |
| `system.img` | Android system partition (ext4) |
| `vendor.img` | Vendor partition with gfxstream HALs |
| `userdata.img` | Empty user data partition |

## System Requirements

- **OS**: Ubuntu 22.04+ or Fedora 38+
- **Disk**: 400 GB free (AOSP source + build artifacts)
- **RAM**: 32 GB minimum, 64 GB recommended
- **CPU**: 8+ cores recommended
- **Packages**: See [Build Instructions](#build-instructions)

## Features

- AOSP 16 (Android 16), x86_64 architecture
- Virtio drivers built-in (GPU, input, net, sound, block)
- gfxstream gralloc + hwcomposer HALs for GPU acceleration
- libndk_translation for ARM app compatibility (optional)
- MicroG pre-installed as default Google Services replacement
- Signature spoofing for MicroG compatibility
- Setup wizard disabled, ADB enabled by default
- Emulator-optimized defaults (animations, timeouts)

## Build Instructions

### Prerequisites

Ubuntu 22.04+:
```bash
sudo apt install -y git-core gnupg flex bison build-essential zip curl \
  zlib1g-dev libc6-dev-i386 x11proto-core-dev libx11-dev lib32z1-dev \
  libgl1-mesa-dev libxml2-utils xsltproc unzip fontconfig python3 \
  repo openjdk-21-jdk
```

Fedora 38+:
```bash
sudo dnf install -y git gnupg flex bison gcc gcc-c++ make zip curl \
  zlib-devel glibc-devel.i686 libX11-devel libxml2 xsltproc unzip \
  fontconfig python3 java-21-openjdk-devel
```

Install `repo` tool if not available:
```bash
mkdir -p ~/.local/bin
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/.local/bin/repo
chmod a+x ~/.local/bin/repo
export PATH="$HOME/.local/bin:$PATH"
```

### Building

```bash
# Clone this repository
git clone https://github.com/nux-emulator/nux-android-image.git
cd nux-android-image

# Build with default settings
./scripts/build.sh --version 2026.03.1

# Build with ARM translation enabled
./scripts/build.sh --version 2026.03.1 --with-arm-translation

# Build specific variant
./scripts/build.sh --version 2026.03.1 --variant userdebug

# Show all options
./scripts/build.sh --help
```

### Build Flags

| Flag | Default | Description |
|------|---------|-------------|
| `--version` | Required | Version string (YYYY.MM.patch) |
| `--variant` | `userdebug` | Build variant (`userdebug` or `user`) |
| `--with-arm-translation` | Off | Include libndk_translation |
| `--jobs` | `$(nproc)` | Parallel build jobs |
| `--skip-sync` | Off | Skip repo sync (use existing source) |
| `--output` | `./out/images/` | Output directory for artifacts |

### Output

After a successful build, artifacts are in `./out/images/`:
```
out/images/
├── nux-boot-2026.03.1.img
├── nux-system-2026.03.1.img
├── nux-vendor-2026.03.1.img
├── nux-userdata-2026.03.1.img
└── SHA256SUMS
```

## Troubleshooting

### Out of disk space
AOSP builds require ~400 GB. Use `df -h` to check. Consider using a separate partition or external drive.

### Java version errors
AOSP 16 requires JDK 21. Ensure `java -version` shows 21.x.

### repo sync failures
Network issues are common with large syncs. Re-run `./scripts/build.sh` with `--skip-sync` if source is already synced, or retry the sync.

### Build failures after AOSP update
Run `make clean` in the AOSP tree, then rebuild. If the signature spoofing patch fails to apply, check for upstream changes in `frameworks/base`.

## License

GPLv3 — see [LICENSE](LICENSE).
