#!/usr/bin/env python3
"""Create Godot-style .uid sidecars for new scripts if missing."""

from __future__ import annotations

import hashlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ALPH = "abcdefghijklmnopqrstuvwxyz0123456789"


def uid_for(path: Path) -> str:
    digest = hashlib.sha1(str(path.as_posix()).encode("utf-8")).digest()
    chars = []
    n = int.from_bytes(digest[:8], "big")
    for _ in range(13):
        chars.append(ALPH[n % len(ALPH)])
        n //= len(ALPH)
    return "uid://" + "".join(chars)


def main() -> None:
    for path in ROOT.rglob("*.gd"):
        uid_path = path.with_suffix(".gd.uid")
        if uid_path.exists():
            continue
        uid_path.write_text(uid_for(path.relative_to(ROOT)) + "\n", encoding="utf-8")
        print(uid_path)


if __name__ == "__main__":
    main()
