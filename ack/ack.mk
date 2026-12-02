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

# QRTR: the name service is in the kernel
PRODUCT_COPY_FILES += \
    $(ACK_PATH)/init/zz-ack-qrtr.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/zz-ack-qrtr.rc

# Bluetooth: the UART has another name
PRODUCT_COPY_FILES += \
    $(ACK_PATH)/init/zz-ack-bt.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/zz-ack-bt.rc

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
