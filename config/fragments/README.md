# Optional configuration fragments

The default build uses `config/buildinfo/mainline.config.buildinfo` directly.
Additional fragments can be added by extending `scripts/gen-config.sh` with an
`--fragment` option; do not silently enable packages that have not been checked
against the pinned OpenWrt revision.
