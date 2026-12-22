# Safety

This repository is a build/research scaffold. It does not access, modify, or
flash a router. Do not add flashing commands to CI or release documentation.

The `linksys_ln1400_experimental` profile is not hardware-validated. In
particular, do not assume that a successful OpenWrt make means the image will
boot. The stock LN1400 uses a QSDK kernel, CNSS2 wireless support, eMMC A/B,
and a Linksys FIT/trailer layout; the experimental profile uses upstream
qualcommbe and a different image construction path.

Before any future hardware test, prepare a known-good recovery image, a
serial console, and a separate test unit. Those steps are outside this
repository's scope.
