#!/usr/bin/env bash
# Shared helpers for the LN1400 builder. Source this file; do not execute it.
set -euo pipefail

BUILDER_ROOT="${BUILDER_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
export BUILDER_ROOT

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
err()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; }
die()  { err "$*"; exit 1; }

need_cmd() {
	local c
	for c in "$@"; do
		command -v "$c" >/dev/null 2>&1 || die "required command not found: $c"
	done
}

require_file() {
	[ -f "$1" ] || die "file not found: $1"
}

sha256_file() {
	sha256sum "$1" | awk '{print $1}'
}

build_stamp() { date -u +%Y%m%d-%H%M; }

sanitize_ref() {
	printf '%s\n' "${1:-unknown}" | sed 's|[^A-Za-z0-9._-]|_|g; s|__*|_|g; s|^_||; s|_$||'
}
