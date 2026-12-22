#!/usr/bin/env bash
# Download and verify the official Linksys LN14 GPL source archive.
# The archive is source evidence; this script does not build or flash firmware.
set -euo pipefail
. "$(dirname "$0")/common.sh"

URL="https://downloads.linksys.com/support/assets/gpl/LN14_v1.0.14.216698.tgz"
SHA256="c66bdb3debeedeabe857352d75f3f6f50f32fb1bab3bc42f3e76b8e61f9cbd6e"
DEST=""
ARCHIVE=""
while [ $# -gt 0 ]; do
	case "$1" in
		--dest)    DEST="$2"; shift 2 ;;
		--archive) ARCHIVE="$2"; shift 2 ;;
		-h|--help) sed -n '2,7p' "$0"; exit 0 ;;
		*) die "unknown argument: $1" ;;
	esac
done
[ -n "$DEST" ] || die "--dest is required"
need_cmd tar sha256sum
if [ -z "$ARCHIVE" ]; then
	need_cmd curl
	mkdir -p "$DEST"
	ARCHIVE="$DEST/LN14_v1.0.14.216698.tgz"
	if [ ! -f "$ARCHIVE" ]; then
		log "downloading official LN14 GPL archive"
		curl -fL --retry 2 --connect-timeout 20 -o "$ARCHIVE" "$URL"
	fi
fi
require_file "$ARCHIVE"
ACTUAL="$(sha256_file "$ARCHIVE")"
[ "$ACTUAL" = "$SHA256" ] || die "GPL archive SHA256 mismatch: expected $SHA256, got $ACTUAL"
mkdir -p "$DEST"
tar -xzf "$ARCHIVE" -C "$DEST" publication/src/linux publication/README.txt
require_file "$DEST/publication/src/linux/linux-5.4.213.tar.xz"
require_file "$DEST/publication/src/linux/patches/000_bsp_spf12_2_csu1_1.patch"
require_file "$DEST/publication/src/linux/patches/002_OAKSP1_dts.patch"
printf 'Verified GPL source: %s\n' "$DEST/publication/src/linux"
printf 'Archive SHA256: %s\n' "$ACTUAL"
