# Build notes

## Pinned inputs

* OpenWrt: `04fa32b0a0a5a73d00a9c8904037d1fc014c5d2f`
* Linux for DTS compile check: v6.18
* LN14 GPL archive SHA256:
  `c66bdb3debeedeabe857352d75f3f6f50f32fb1bab3bc42f3e76b8e61f9cbd6e`

## Local validation

Use a fresh build directory for every invocation:

```bash
./scripts/build.sh --workdir /tmp/ln1400-check --check-only --skip-feeds
```

The script fetches OpenWrt, applies both patches strictly, runs
`make defconfig`, and fails if the experimental device or candidate Wi-Fi
packages are not selected. `--skip-feeds` is useful for an offline
configuration check; a full build should normally install feeds.

DTS check:

```bash
./scripts/validate-dts.sh --kernel /path/to/linux-v6.18
```

The DTS check is a compiler check only. It does not validate pinmux,
power rails, calibration, PCIe link training, or radio firmware.

## Full experimental build

```bash
./scripts/build.sh --workdir /tmp/ln1400-build --allow-experimental --jobs 8
```

The build updates the required `packages` and `luci` feeds, installs only the
packages needed by this profile, downloads sources, runs OpenWrt make, and collects
images plus `.config`, commit ID, timestamp and SHA256 metadata. The output
is intentionally marked `experimental-not-validated-for-flashing`.

## CI

`lint.yml` runs without device access. `build.yml` runs source/config
validation on every push/PR and offers an opt-in manual full build. It
uploads artifacts but does not create public releases.

## Troubleshooting

* `git apply` failure: use a fresh workdir and the pinned OpenWrt commit;
  fuzzy patching is deliberately disabled.
* Device not selected: verify that `0002-add-ln1400-experimental-image.patch`
  was applied before `gen-config.sh`.
* Missing Wi-Fi package: run feeds update/install or inspect the pinned
  package name; do not silently remove the required-package check.
* DTS include errors: use a Linux v6.18 tree with `arch/arm64/boot/dts/qcom`,
  `include/dt-bindings`, `include/uapi/linux`, and `scripts/dtc` present.
