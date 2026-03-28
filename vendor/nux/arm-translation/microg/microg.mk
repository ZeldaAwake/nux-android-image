#
# microg.mk — Include MicroG + app stores as vendor apps
#
# Components:
#   - GmsCore: Core Google Play Services replacement
#   - FakeStore: Placeholder Play Store (required by MicroG)
#   - AuroraStore: Open-source Play Store client
#   - FDroid: Open-source app repository
#

PRODUCT_PACKAGES += \
    GmsCore \
    FakeStore \
    AuroraStore \
    FDroid \
    nux-microg-privapp-permissions
