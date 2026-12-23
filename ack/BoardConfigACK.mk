# Kernels based on the Android Common Kernel (6.x). A device selects them by
# setting TARGET_KERNEL_ACK := true in its device.mk (before inheriting
# common.mk), adding its config fragment to TARGET_KERNEL_CONFIG and naming
# its dtb in BOARD_KERNEL_APPEND_DTBS.

ifeq ($(TARGET_KERNEL_ACK),true)

# Built from source, also the source of the userspace UAPI headers
TARGET_KERNEL_SOURCE := kernel/motorola/sdm660-6.12
TARGET_KERNEL_CONFIG := gki_defconfig
BOARD_KERNEL_IMAGE_NAME := Image.gz
# The AutoFDO profile in the tree is GKI's, recorded on another kernel: with
# it clang spends tens of minutes on some files. Build without one, as the
# tested kernels were.
TARGET_KERNEL_CLANG_AUTOFDO_PROFILE := none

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
# GKI zeroes every page and slab object it hands out (INIT_ON_ALLOC_DEFAULT_ON):
# a hardening default that costs the A53s on every allocation, and that the
# 4.19 kernel never had
BOARD_KERNEL_CMDLINE += init_on_alloc=0

# DEBUG (hang diagnosis kit, drop for release): keep the consoles, ramoops
# included, through suspend, and let every level reach them, so the last
# lines before a hang survive in pstore. Later loglevel= wins.
BOARD_KERNEL_CMDLINE += no_console_suspend loglevel=8 pm_debug_messages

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
