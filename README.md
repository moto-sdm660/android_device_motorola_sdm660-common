Copyright 2018 - The LineageOS Project

Device configuration for Motorola SDM660 Devices
================================================

Common tree for the Motorola sdm630/sdm636/sdm660 devices on the sdm660
4.19 kernel (github.com/moto-sdm660/android_kernel_motorola_sdm660).

Devices:

* Motorola moto x4 (payton): supported
* Motorola moto g7 plus (lake): work in progress
* Motorola moto g6 plus (evert): paused (needs a device to debug the display)
* Motorola moto z3 play (beckham): planned
* Motorola one power (chef): planned

Each device tree provides what depends on its SoC or its blobs:

* configs/powerhint.json: the libperfmgr power HAL boosts, tuned for the
  SoC's CPU clusters (sdm630 and sdm636 differ).
* The Vulkan renderers (TARGET_USES_VULKAN, debug.renderengine.backend),
  only on devices whose vendor blobs carry a Vulkan driver.
* The boot control HAL, when the QTI one does not fit the device
  (payton uses its own AIDL HAL over the legacy bootctrl.qcom code).

Kernel 6.12
-----------

A device can use the Android Common Kernel 6.12
(github.com/moto-sdm660/android_kernel_motorola_sdm660-6.12, checked out at
kernel/motorola/sdm660-6.12) instead of 4.19 by setting
`TARGET_KERNEL_ACK := true` in its device.mk, before inheriting common.mk.
The kernel is built from source from gki_defconfig plus the fragment the
device adds to `TARGET_KERNEL_CONFIG`, with its dtb appended
(`BOARD_KERNEL_APPEND_DTBS`), and it also provides the userspace UAPI
headers. This tree then provides, under `ack/`:

* the kernel command line and properties of that kernel, without the
  4.19-only ones (lpm_levels, service_locator, the eBPF version override);
* the display through drm/msm and drm_hwcomposer on the Qualcomm gralloc;
* the fixes that follow from the 6.x kernel: the in-kernel QRTR name
  service and the name of the Bluetooth UART;
* placeholders for the health and LiveDisplay HALs, and software KeyMint and
  gatekeeper, until the charger driver and qseecom are validated there.

Devices that do not set the switch are unchanged.
