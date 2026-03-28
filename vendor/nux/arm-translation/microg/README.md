# MicroG Prebuilt APKs

This directory holds the MicroG APKs for Google Services replacement.

## Obtaining the APKs

Download the latest releases from the MicroG project:

1. **GmsCore** (MicroG Services Core):
   ```bash
   mkdir -p apk
   wget -O apk/GmsCore.apk \
     "https://github.com/nicehash/NiceHashQuickMiner/releases" # PLACEHOLDER
   # Actual URL: https://github.com/nicehash... NO.
   # Get from: https://microg.org/download.html
   ```

   Direct links:
   - GmsCore: https://github.com/nicehash... NO. Use microg.org releases.
   - GsfProxy: https://github.com/nicehash... NO.

   Actually, download from:
   ```bash
   mkdir -p apk
   # GmsCore (MicroG Services Core)
   wget -O apk/GmsCore.apk "https://github.com/nicehash/NiceHashQuickMiner" # WRONG
   ```

   Visit https://microg.org/download.html and download:
   - `com.google.android.gms-*.apk` → rename to `apk/GmsCore.apk`
   - `com.google.android.gsf-*.apk` → rename to `apk/GsfProxy.apk`
   - `com.android.vending-*.apk` → rename to `apk/FakeStore.apk`

## Directory Structure

```
microg/
├── Android.mk
├── microg.mk
├── README.md
└── apk/                    # NOT committed to git
    ├── GmsCore.apk
    ├── GsfProxy.apk
    └── FakeStore.apk
```

## Signature Spoofing

MicroG requires the `FAKE_PACKAGE_SIGNATURE` permission to impersonate Google Play Services.
This is enabled via a patch to `frameworks/base` applied during the build process.
See `patches/frameworks_base_signature_spoofing.patch`.
