#
# microg.mk — Include MicroG prebuilt APKs as privileged system apps
#
# MicroG components:
#   - GmsCore: Core Google Play Services replacement
#   - GsfProxy: Google Services Framework proxy
#   - FakeStore: Placeholder Play Store
#

MICROG_PATH := vendor/nux/microg

PRODUCT_PACKAGES += \
    GmsCore \
    GsfProxy \
    FakeStore
