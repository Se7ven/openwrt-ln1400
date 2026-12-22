#!/usr/bin/env bash
# Fetch a pinned OpenWrt source tree. This script never touches a router.
set -euo pipefail
. "$(dirname "$0")/common.sh"

TREE=""
REF="04fa32b0a0a5a73d00a9c8904037d1fc014c5d2f"
while [ $# -gt 0 ]; do
	case "$1" in
		--tree)  TREE="$2"; shift 2 ;;
		--ref)   REF="$2"; shift 2 ;;
		-h|--help) sed -n '2,8p' "$0"; exit 0 ;;
		*) die "unknown argument: $1" ;;
	esac
done
[ -n "$TREE" ] || die "--tree is required"
need_cmd git

if [ -e "$TREE" ] && [ ! -d "$TREE/.git" ]; then
	die "destination exists and is not a git checkout: $TREE"
fi
if [ ! -d "$TREE/.git" ]; then
	mkdir -p "$(dirname "$TREE")"
	git init -q "$TREE"
	git -C "$TREE" remote add origin https://github.com/openwrt/openwrt.git
fi

log "fetching OpenWrt ${REF} into ${TREE}"
git -C "$TREE" fetch --depth 1 origin "$REF"
git -C "$TREE" checkout --detach FETCH_HEAD
HEAD="$(git -C "$TREE" rev-parse HEAD)"
[ -n "$HEAD" ] || die "could not resolve the requested OpenWrt revision"
printf 'OpenWrt commit: %s\n' "$HEAD"
