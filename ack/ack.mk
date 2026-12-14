# Userspace for ACK (6.x) kernels, see BoardConfigACK.mk
ACK_PATH := device/motorola/sdm660-common/ack

# Display: KGSL renders with the Adreno blobs on the Qualcomm gralloc (ION),
# drm/msm scans out, drm_hwcomposer composes
PRODUCT_PACKAGES += \
    com.android.hardware.graphics.composer.drm_hwcomposer \
    vulkan.pastel

PRODUCT_COPY_FILES += \
    $(ACK_PATH)/init/zz-ack-display.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/zz-ack-display.rc

PRODUCT_VENDOR_PROPERTIES += \
    ro.vendor.hwc.drm.present_fence_not_reliable=true \
    vendor.hwc.drm.device=/dev/dri/card0

# Incremental FS: the ACK kernel has CONFIG_INCREMENTAL_FS; lets Play and
# adb install --incremental stream large apps while installing
PRODUCT_VENDOR_PROPERTIES += \
    ro.incremental.enable=yes

# QRTR: the name service is in the kernel
PRODUCT_COPY_FILES += \
    $(ACK_PATH)/init/zz-ack-qrtr.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/zz-ack-qrtr.rc

# Bluetooth: the UART has another name
PRODUCT_COPY_FILES += \
    $(ACK_PATH)/init/zz-ack-bt.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/zz-ack-bt.rc

# Hardware watchdog
PRODUCT_COPY_FILES += \
    $(ACK_PATH)/init/zz-ack-watchdog.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/zz-ack-watchdog.rc

# CPU frequency scaling: the SAW AVS interface, once the system is up
PRODUCT_COPY_FILES += \
    $(ACK_PATH)/init/zz-ack-saw.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/zz-ack-saw.rc

# CPU idle: the cluster and system states, once the system is up
PRODUCT_COPY_FILES += \
    $(ACK_PATH)/init/zz-ack-cpuidle.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/zz-ack-cpuidle.rc

# The health and LiveDisplay HALs need drivers the ACK kernel doesn't have
# (yet): replace them
PRODUCT_PACKAGES += \
    ack_no_lineage_health \
    ack_no_livedisplay

# Software KeyMint and gatekeeper (see BoardConfigACK.mk): the device must not
# add the TZ ones (keymaster@3.0, gatekeeper@1.0) when it sets TARGET_KERNEL_ACK
PRODUCT_PACKAGES += \
    android.hardware.security.keymint-service.nonsecure \
    com.android.hardware.gatekeeper.nonsecure

# USB: the Qualcomm IUsb HAL reads the port from /sys/class/typec, which the
# kernel has no driver for (the PM660 charger does not register a port), so it
# reports a port with no roles and Settings greys out the USB options. Use the
# basic HAL, which reports a fixed device port; the gadget HAL stays the Qualcomm one
PRODUCT_PACKAGES += \
    android.hardware.usb-service.basic

# The camera HAL (and mediacodec, widevine, mm-pp-daemon) look for
# "display.qservice" on vndbinder. The Qualcomm HWC registers it, drm_hwcomposer
# does not: without it the HAL waits five seconds, twice per open
PRODUCT_PACKAGES += \
    qdservice
