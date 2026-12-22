#!/usr/bin/env bash
# Build the experimental LN1400 OpenWrt profile. No device is accessed.
#
# Check-only mode prepares and validates the source/configuration:
#   ./scripts/build.sh --workdir /tmp/ln1400 --check-only
# A real image build additionally requires --allow-experimental because the
# LN1400 DTS and image layout are not yet validated on hardware.
set -euo pipefail
. "$(dirname "$0")/common.sh"

WORKDIR=""
REF="04fa32b0a0a5a73d00a9c8904037d1fc014c5d2f"
JOBS="$(nproc 2>/dev/null || echo 4)"
SKIP_FETCH=0
SKIP_DOWNLOAD=0
SKIP_FEEDS=0
SKIP_BUILD=0
CHECK_ONLY=0
ALLOW_EXPERIMENTAL=0
STAMP=""
while [ $# -gt 0 ]; do
	case "$1" in
		--workdir)          WORKDIR="$2"; shift 2 ;;
		--ref)              REF="$2"; shift 2 ;;
		--jobs)             JOBS="$2"; shift 2 ;;
		--skip-fetch)       SKIP_FETCH=1; shift ;;
		--skip-download)    SKIP_DOWNLOAD=1; shift ;;
		--skip-feeds)       SKIP_FEEDS=1; shift ;;
		--skip-build)       SKIP_BUILD=1; shift ;;
		--check-only)       CHECK_ONLY=1; shift ;;
		--allow-experimental) ALLOW_EXPERIMENTAL=1; shift ;;
		--stamp)            STAMP="$2"; shift 2 ;;
		-h|--help)          sed -n '2,12p' "$0"; exit 0 ;;
		*) die "unknown argument: $1" ;;
	esac
done
[ -n "$WORKDIR" ] || die "--workdir is required"
TREE="$WORKDIR/openwrt"
OUT="$WORKDIR/out"
mkdir -p "$WORKDIR" "$OUT"

if [ "$SKIP_FETCH" -eq 0 ]; then
	"$BUILDER_ROOT/scripts/fetch-source.sh" --tree "$TREE" --ref "$REF"
fi
[ -d "$TREE" ] || die "OpenWrt tree not found: $TREE"
SERIES="$BUILDER_ROOT/patches/mainline/series"
# Always apply the series to the disposable build tree. This makes the
# device symbol visible to Kconfig in both check-only and real builds.
"$BUILDER_ROOT/scripts/apply-patches.sh" --tree "$TREE" --series "$SERIES"
if [ "$SKIP_FEEDS" -eq 0 ]; then
	log "updating and installing required OpenWrt feeds"
	# Install only packages needed by this profile. Installing every feed
	# pulls unrelated Qt/video packages and can produce recursive Kconfig
	# dependencies on current upstream.
	(cd "$TREE" && ./scripts/feeds update packages)
	(cd "$TREE" && ./scripts/feeds update luci)
	(cd "$TREE" && ./scripts/feeds install -p packages f2fsck mkf2fs)
	(cd "$TREE" && ./scripts/feeds install -p luci luci luci-ssl)
fi
"$BUILDER_ROOT/scripts/gen-config.sh" --tree "$TREE"

if [ "$CHECK_ONLY" -eq 1 ]; then
	log "check-only completed; no image was built"
	exit 0
fi
[ "$ALLOW_EXPERIMENTAL" -eq 1 ] || die "refusing a real build without --allow-experimental; LN1400 support is experimental"
[ "$SKIP_BUILD" -eq 0 ] || die "--skip-build cannot be combined with a real build; use --check-only for validation"

cd "$TREE"
if [ "$SKIP_DOWNLOAD" -eq 0 ]; then
	log "downloading OpenWrt sources"
	make download -j"$JOBS"
fi
log "building OpenWrt (experimental; jobs=$JOBS)"
make -j"$JOBS" V=s

[ -n "$STAMP" ] || STAMP="$(build_stamp)"
RELEASE_ID="ln1400-experimental-$(sanitize_ref "$REF")-$STAMP"
"$BUILDER_ROOT/scripts/collect-artifacts.sh" --tree "$TREE" --out "$OUT" --release-id "$RELEASE_ID"
log "artifacts are in $OUT; they are experimental and must not be flashed"
