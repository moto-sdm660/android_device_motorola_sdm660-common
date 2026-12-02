# Kernels based on the Android Common Kernel (6.x). A device selects them by
# setting TARGET_KERNEL_ACK := true in its device.mk (before inheriting
# common.mk) and pointing TARGET_PREBUILT_KERNEL at its Image.gz-dtb.

ifeq ($(TARGET_KERNEL_ACK),true)

# No kernel source in the tree: the build system takes TARGET_PREBUILT_KERNEL
TARGET_KERNEL_SOURCE := kernel/google/common-6.12
TARGET_KERNEL_VERSION := 6.12

# The 4.19 parameters (lpm_levels, service_locator, ehci-hcd.park) do not
# exist there. The clk/pd/regulator_ignore_unused trio keeps what the
# bootloader left on (display, splash) until the drivers own it.
BOARD_KERNEL_CMDLINE := androidboot.hardware=qcom androidboot.configfs=true
BOARD_KERNEL_CMDLINE += androidboot.usbcontroller=a800000.dwc3
BOARD_KERNEL_CMDLINE += swiotlb=2048 loop.max_part=7
BOARD_KERNEL_CMDLINE += printk.devkmsg=on log_buf_len=16M
BOARD_KERNEL_CMDLINE += clk_ignore_unused pd_ignore_unused regulator_ignore_unused
BOARD_KERNEL_CMDLINE += firmware_class.path=/vendor/firmware
# The splash framebuffer is Android's screen: keep the kernel console off it
BOARD_KERNEL_CMDLINE += fbcon=map:9 loglevel=7

# The kernel is new enough for the eBPF checks: no version override (netd
# expects the behaviour of the real kernel and aborts with a fake 5.10)
TARGET_PRODUCT_PROP := $(filter-out %/sdm660-common/product.prop,$(TARGET_PRODUCT_PROP))
TARGET_PRODUCT_PROP += $(PLATFORM_PATH)/ack/product.prop
TARGET_ODM_PROP += $(PLATFORM_PATH)/ack/odm.prop

# Software KeyMint: the TZ keymaster needs /dev/qseecom, which is not validated
# on the 6.12 kernel yet
DEVICE_MANIFEST_FILE := $(filter-out %/keymaster_3.xml %/keymaster_4.xml,$(DEVICE_MANIFEST_FILE))

endif
