#!/usr/bin/env python3
"""Static validation for the builder repository (no network or device access)."""
from __future__ import annotations

import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]


def main() -> int:
    errors: list[str] = []
    for script in sorted((ROOT / "scripts").glob("*.sh")):
        result = subprocess.run(["bash", "-n", str(script)], capture_output=True, text=True)
        if result.returncode:
            errors.append(f"{script.name}: {result.stderr.strip()}")
    for script in sorted((ROOT / "scripts").glob("*.py")):
        try:
            compile(script.read_text(encoding="utf-8"), str(script), "exec")
        except (OSError, SyntaxError) as exc:
            errors.append(f"{script.name}: {exc}")
    series = ROOT / "patches/mainline/series"
    if not series.is_file():
        errors.append("patches/mainline/series is missing")
    else:
        for line in series.read_text(encoding="utf-8").splitlines():
            line = line.split("#", 1)[0].strip()
            if not line:
                continue
            fields = line.split()
            if len(fields) != 2 or fields[0] != "apply":
                errors.append(f"invalid series line: {line}")
            elif not (series.parent / fields[1]).is_file():
                errors.append(f"missing patch: {fields[1]}")
    for workflow in sorted((ROOT / ".github/workflows").glob("*.yml")):
        try:
            import yaml
            yaml.safe_load(workflow.read_text(encoding="utf-8"))
        except ImportError:
            # GitHub's own parser remains the authority in the lint workflow.
            continue
        except Exception as exc:
            errors.append(f"{workflow.name}: {exc}")
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print("static validation passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
