#
# AndroidProducts.mk — registers Nux Emulator lunch targets
#

PRODUCT_MAKEFILES := \
    nux_emulator:$(LOCAL_DIR)/nux_emulator.mk

COMMON_LUNCH_CHOICES := \
    nux_emulator-bp2a-userdebug \
    nux_emulator-bp2a-user
