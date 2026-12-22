#!/usr/bin/env bash
# Collect images and provenance metadata from a completed experimental build.
set -euo pipefail
. "$(dirname "$0")/common.sh"

TREE=""
OUT=""
RELEASE_ID="ln1400-experimental"
while [ $# -gt 0 ]; do
	case "$1" in
		--tree)       TREE="$2"; shift 2 ;;
		--out)        OUT="$2"; shift 2 ;;
		--release-id) RELEASE_ID="$2"; shift 2 ;;
		-h|--help)    sed -n '2,6p' "$0"; exit 0 ;;
		*) die "unknown argument: $1" ;;
	esac
done
[ -n "$TREE" ] || die "--tree is required"
[ -n "$OUT" ] || die "--out is required"
[ -d "$TREE" ] || die "tree not found: $TREE"
need_cmd find sha256sum python3
mkdir -p "$OUT"
shopt -s nullglob
IMAGES=("$TREE"/bin/targets/qualcommbe/ipq95xx/*linksys_ln1400_experimental*)
[ ${#IMAGES[@]} -gt 0 ] || die "no LN1400 experimental images found under $TREE/bin/targets/qualcommbe/ipq95xx"
for image in "${IMAGES[@]}"; do
	[ -f "$image" ] || continue
	cp -f "$image" "$OUT/"
done
[ -f "$TREE/.config.used" ] && cp -f "$TREE/.config.used" "$OUT/config-used.config"
[ -f "$TREE/config.buildinfo" ] && cp -f "$TREE/config.buildinfo" "$OUT/config.buildinfo"
{
	printf 'release_id=%s\n' "$RELEASE_ID"
	printf 'openwrt_commit=%s\n' "$(git -C "$TREE" rev-parse HEAD)"
	printf 'built_utc=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
	printf 'status=experimental-not-validated-for-flashing\n'
} > "$OUT/build-info.txt"
python3 - "$OUT" "$RELEASE_ID" <<'PY'
import json, pathlib, sys
out = pathlib.Path(sys.argv[1])
(out / "release.json").write_text(json.dumps({
    "tag": sys.argv[2],
    "name": sys.argv[2],
    "experimental": True,
    "flashing_allowed": False,
}, indent=2) + "\n")
PY
(
	cd "$OUT"
	find . -maxdepth 1 -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
)
log "collected ${#IMAGES[@]} image candidate(s) in $OUT"
