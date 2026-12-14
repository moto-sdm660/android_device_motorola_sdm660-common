# Kernels based on the Android Common Kernel (6.x). A device selects them by
# setting TARGET_KERNEL_ACK := true in its device.mk (before inheriting
# common.mk) and pointing TARGET_PREBUILT_KERNEL at its Image.gz-dtb.

ifeq ($(TARGET_KERNEL_ACK),true)

# The kernel is the prebuilt TARGET_PREBUILT_KERNEL, never built from source.
# The 4.19 tree is only the source of the UAPI headers the userspace is built
# against (linux/msm_kgsl.h, linux/msm_ipa.h...): the 6.12 tree is not in the
# manifest and those headers are the ones the vendor blobs were made for.
TARGET_KERNEL_SOURCE := kernel/motorola/sdm660
TARGET_KERNEL_CONFIG := vendor/sdm660-perf_defconfig
TARGET_FORCE_PREBUILT_KERNEL := true
TARGET_KERNEL_VERSION := 6.12

# The 4.19 parameters (lpm_levels, service_locator, ehci-hcd.park) do not
# exist there.
BOARD_KERNEL_CMDLINE := androidboot.hardware=qcom androidboot.configfs=true
BOARD_KERNEL_CMDLINE += androidboot.usbcontroller=a800000.dwc3
BOARD_KERNEL_CMDLINE += swiotlb=2048 loop.max_part=7
BOARD_KERNEL_CMDLINE += printk.devkmsg=on log_buf_len=4M
# The clk/pd/regulator_ignore_unused trio keeps every clock, power domain and
# regulator the bootloader left on, forever: a bring-up crutch that costs
# battery. TARGET_IGNORE_UNUSED := true brings it back.
ifeq ($(TARGET_IGNORE_UNUSED),true)
BOARD_KERNEL_CMDLINE += clk_ignore_unused pd_ignore_unused regulator_ignore_unused
endif
BOARD_KERNEL_CMDLINE += firmware_class.path=/vendor/firmware
# Keep the cluster and system idle states off until the boot completes, as
# lpm_levels.sleep_disabled=1 did on 4.19: zz-ack-cpuidle.rc releases them
BOARD_KERNEL_CMDLINE += cpuidle_psci_domain.hold_domain_states=1
# The splash framebuffer is Android's screen: keep the kernel console off it
BOARD_KERNEL_CMDLINE += fbcon=map:9 loglevel=4

# The kernel is new enough for the eBPF checks: no version override (netd
# expects the behaviour of the real kernel and aborts with a fake 5.10)
TARGET_PRODUCT_PROP := $(filter-out %/sdm660-common/product.prop,$(TARGET_PRODUCT_PROP))
TARGET_PRODUCT_PROP += $(PLATFORM_PATH)/ack/product.prop
TARGET_ODM_PROP += $(PLATFORM_PATH)/ack/odm.prop

# Software KeyMint: the TZ keymaster needs /dev/qseecom, which is not validated
# on the 6.12 kernel yet
DEVICE_MANIFEST_FILE := $(filter-out %/keymaster_3.xml %/keymaster_4.xml,$(DEVICE_MANIFEST_FILE))

# Sepolicy for the 6.12 drivers and paths
BOARD_VENDOR_SEPOLICY_DIRS += $(PLATFORM_PATH)/ack/sepolicy

endif
