#
# microg.mk — Include MicroG prebuilt APKs as privileged vendor apps
#
# MicroG components:
#   - GmsCore: Core Google Play Services replacement
#   - FakeStore: Placeholder Play Store
#   - GsfProxy: Removed (targets SDK 23, too old for Android 16)
#

PRODUCT_PACKAGES += \
    GmsCore \
    FakeStore \
    nux-microg-privapp-permissions
