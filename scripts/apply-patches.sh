#!/usr/bin/env bash
# Apply the LN1400 patch series strictly. No fuzzy patch fallback is allowed.
set -euo pipefail
. "$(dirname "$0")/common.sh"

TREE=""
SERIES=""
CHECK=0
while [ $# -gt 0 ]; do
	case "$1" in
		--tree)  TREE="$2"; shift 2 ;;
		--series) SERIES="$2"; shift 2 ;;
		--check) CHECK=1; shift ;;
		-h|--help) sed -n '2,7p' "$0"; exit 0 ;;
		*) die "unknown argument: $1" ;;
	esac
done
[ -n "$TREE" ] || die "--tree is required"
[ -n "$SERIES" ] || die "--series is required"
[ -d "$TREE" ] || die "tree not found: $TREE"
require_file "$SERIES"
need_cmd git
SERIES_DIR="$(cd "$(dirname "$SERIES")" && pwd)"
COUNT=0
while IFS= read -r line || [ -n "$line" ]; do
	line="${line%%#*}"
	line="$(printf '%s\n' "$line" | xargs)"
	[ -n "$line" ] || continue
	set -- $line
	[ "$1" = "apply" ] || die "unsupported series directive: $line"
	[ $# -eq 2 ] || die "invalid series line: $line"
	PATCH_FILE="$SERIES_DIR/$2"
	require_file "$PATCH_FILE"
	log "checking ${2}"
	git -C "$TREE" apply --check --whitespace=nowarn "$PATCH_FILE"
	if [ "$CHECK" -eq 0 ]; then
		git -C "$TREE" apply --whitespace=nowarn "$PATCH_FILE"
	fi
	COUNT=$((COUNT + 1))
done < "$SERIES"
[ "$COUNT" -gt 0 ] || die "empty patch series: $SERIES"
if [ "$CHECK" -eq 1 ]; then
	log "all ${COUNT} patch(es) apply cleanly (check-only)"
else
	log "applied ${COUNT} patch(es)"
fi
