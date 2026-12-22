#!/usr/bin/env bash
# Compile-check the experimental DTS against a Linux v6.18 source tree.
set -euo pipefail
. "$(dirname "$0")/common.sh"

KERNEL=""
PATCH="$BUILDER_ROOT/patches/mainline/0001-add-ln1400-experimental-dts.patch"
while [ $# -gt 0 ]; do
	case "$1" in
		--kernel) KERNEL="$2"; shift 2 ;;
		--patch)  PATCH="$2"; shift 2 ;;
		-h|--help) sed -n '2,6p' "$0"; exit 0 ;;
		*) die "unknown argument: $1" ;;
	esac
done
[ -n "$KERNEL" ] || die "--kernel is required (Linux v6.18 source)"
[ -d "$KERNEL" ] || die "kernel tree not found: $KERNEL"
require_file "$PATCH"
need_cmd cpp dtc python3
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
python3 "$BUILDER_ROOT/scripts/extract-gpl-dts.py" "$PATCH" \
	ipq9574-linksys-ln1400-experimental.dts "$TMP/ln1400.dts"
cpp -nostdinc \
	-I "$KERNEL/include" \
	-I "$KERNEL/include/dt-bindings/input" \
	-I "$KERNEL/arch/arm64/boot/dts/qcom" \
	-I "$KERNEL/scripts/dtc/include-prefixes" \
	-undef -D__DTS__ -x assembler-with-cpp "$TMP/ln1400.dts" > "$TMP/ln1400.pre.dts"
dtc -I dts -O dtb -Wno-unique_unit_address -o "$TMP/ln1400.dtb" "$TMP/ln1400.pre.dts"
file "$TMP/ln1400.dtb"
log "experimental DTS compiled successfully (compile check only)"
