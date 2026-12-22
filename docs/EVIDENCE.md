# Evidence for the LN1400 build investigation

Дата исследования: 2026-12-22. Все операции были локальными; устройство не
изменялось и не прошивалось.

## Hardware and stock firmware

| Параметр | Значение | Источник |
|---|---|---|
| Product | `oaksp1` (`/etc/product`) | extracted stock rootfs |
| Platform | Linksys/Belkin Rainier, LN14/LN1400 | stock FIT and GPL archive |
| SoC | IPQ9574 | GPL DTS and live PCI/SoC evidence |
| Stock kernel | Linux 5.4.213, 32-bit ARM | `3000/system.dtb` FIT text and GPL `linux.config` |
| Stock config | `CONFIG_CNSS2=y`, QCOM/IPQ options | official GPL `linux.config` |
| Wireless | QCN9224 PCIe, PCI ID `17cb:1109`; separate CNSS2 radio | live PCI evidence and GPL DTS |
| Storage/image | eMMC A/B, ARM FIT, squashfs, `.LINKSYS` trailer | stock image extraction |

`3000/system.dtb` is a **text DTS dump of an ARM FIT**, not a raw DTB.
It describes Linux 5.4.213, load/entry `0x42008000`, and an OakSP1 FDT.
`dtc -I dtb` on it fails with `Blob has incorrect magic number`; this is
expected and is not treated as a device-tree error.

## Official GPL source

Official download page: https://support.linksys.com/kb/article/2764

Archive:
https://downloads.linksys.com/support/assets/gpl/LN14_v1.0.14.216698.tgz

SHA256:
`c66bdb3debeedeabe857352d75f3f6f50f32fb1bab3bc42f3e76b8e61f9cbd6e`

The archive contains:

* `publication/src/linux/linux-5.4.213.tar.xz`
* `publication/src/linux/linux.config`
* `publication/src/linux/patches/000_bsp_spf12_2_csu1_1.patch`
* `publication/src/linux/patches/002_OAKSP1_dts.patch`

`002_OAKSP1_dts.patch` modifies `ipq9574-al02-c4.dts` for OAKSP1. The BSP
patch adds the arm64 board DTS and QCN9224 reserved-memory/PCIe nodes. In
the OAKSP1-patched board DTS, `wifi6` is associated with
`qcn9224_pcie2`, while other radio nodes are disabled. This is evidence for
the PCIe2 starting point used by the experimental DTS, **not proof that
mainline ath12k will initialize the radio**.

The GPL archive is source material under its respective licenses. It does
not include a ready-made upstream OpenWrt LN1400 target or a complete set of
proprietary wireless drivers.

## Upstream OpenWrt

Pinned source commit used by the scripts:
`04fa32b0a0a5a73d00a9c8904037d1fc014c5d2f`

Relevant upstream files:

* `target/linux/qualcommbe/Makefile`: `BOARD=qualcommbe`,
  `SUBTARGETS=ipq95xx`, `KERNEL_PATCHVER=6.18`, `ARCH=aarch64`.
* `target/linux/qualcommbe/image/ipq95xx.mk`: Askey SBE1V1K uses
  `Device/FitImage`, `Device/EmmcImage`, `kmod-ath12k` and
  `ath12k-firmware-qcn9274`; its DTS has PCIe nodes with
  `compatible = "pci17cb,1109"`.
* `target/linux/qualcommbe/dts/ipq9570-sbe1v1k.dts`: closest upstream
  IPQ9574/PCIe example, but it is Askey hardware, not LN1400.
* Linux v6.18 `arch/arm64/boot/dts/qcom/ipq9574.dtsi` and
  `ipq9574-rdp-common.dtsi`: SoC/PCIe definitions used for the compile-only
  DTS check.
* `package/firmware/ipq-wifi/Makefile`: IPQ9574 board files use the ath11k
  installation path; QCN9274 uses ath12k. There is no LN1400 board file in
  the inspected tree.

Upstream also contains ath12k patches mentioning QCN9224, but that is not
evidence of LN1400 board support. No `qcn9224` firmware package was found
in the pinned `linux-firmware` makefile; the experimental profile therefore
uses the closest upstream `ath12k-firmware-qcn9274` candidate and explicitly
marks Wi-Fi compatibility as unproven.

## What is and is not delivered

Delivered and tested locally:

* strict patch application (`git apply --check`, no fuzzy fallback);
* OpenWrt `make defconfig` with the experimental profile selected;
* `kmod-ath12k` and `ath12k-firmware-qcn9274` selected in `.config`;
* experimental DTS preprocessing and `dtc` compilation against Linux v6.18;
* `build.sh --check-only --skip-feeds` on a fresh OpenWrt checkout;
* `build.sh --check-only` with required `packages`/`luci` feeds on a fresh
  OpenWrt checkout (unrelated video/telephony feeds are not installed);
* a complete local `make -j16 V=s` build, producing the experimental FIT,
  initramfs FIT, squashfs sysupgrade image and manifest;
* artifact collection from that real build: initramfs FIT (16,128,612 bytes),
  sysupgrade image (17,316,130 bytes), manifest, `.config`, release metadata
  and SHA256 sums;
* a complete end-to-end `build.sh` run on the larger `/home` filesystem:
  fetch → strict patches → required feeds → config → download → full `make`
  → automatic artifact collection. The resulting initramfs FIT was
  16,549,372 bytes, the sysupgrade tar was 17,776,930 bytes and the manifest
  was 5,306 bytes. Every entry in `SHA256SUMS` passed verification.

An earlier rerun on `/tmp` was terminated because that tmpfs was full; this was
a disk-capacity failure, not a source compilation error. The successful
end-to-end rerun used `/home/se7ven/Downloads/linksys/.build/ln1400-minimal`.

Not claimed:

* bootability of the experimental image;
* Ethernet/switch/PPE functionality;
* CNSS2/internal radio support;
* QCN9224 firmware/calibration compatibility;
* compatibility with the stock eMMC A/B and `.LINKSYS` image format;
* a production OpenWrt release for LN1400.

A real port requires a hardware-specific DTS derived from the GPL board
data, correct calibration/board files, a validated image layout, and testing
on a recoverable test device. No such test was performed here.
