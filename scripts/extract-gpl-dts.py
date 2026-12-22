#!/usr/bin/env python3
"""Extract a board DTS added by a Linksys GPL unified diff.

This is an evidence utility only. It reads the official GPL patch and writes a
text DTS file; it does not parse or flash a firmware image.
"""
from __future__ import annotations

import argparse
import pathlib
import sys


def extract_added_file(patch: pathlib.Path, suffix: str) -> str:
    lines = patch.read_text(encoding="utf-8", errors="replace").splitlines()
    active = False
    in_hunk = False
    output: list[str] = []
    for line in lines:
        if line.startswith("diff "):
            active = suffix in line
            in_hunk = False
            continue
        if not active:
            continue
        if line.startswith("@@"):
            in_hunk = True
            continue
        if in_hunk and line.startswith("+") and not line.startswith("+++"):
            output.append(line[1:])
        elif in_hunk and line.startswith("-"):
            continue
        elif in_hunk and line.startswith(" "):
            output.append(line[1:])
        elif in_hunk and line.startswith("\\"):
            continue
        elif output:
            active = False
    if not output:
        raise ValueError(f"no added file found for {suffix} in {patch}")
    return "\n".join(output) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("patch", type=pathlib.Path)
    parser.add_argument("suffix", help="path substring identifying the new DTS")
    parser.add_argument("output", type=pathlib.Path)
    args = parser.parse_args()
    try:
        content = extract_added_file(args.patch, args.suffix)
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(content, encoding="utf-8")
    except (OSError, ValueError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1
    print(f"extracted {args.output} ({len(content.splitlines())} lines)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
