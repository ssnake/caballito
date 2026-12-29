#!/usr/bin/env python3
"""Puts the game settings of a preset into Tequila's settings.ini and keeps a copy of the old file.

Usage: apply-preset.py <preset name> <path to settings.ini>
"""
import datetime
import pathlib
import re
import shutil
import sys


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    preset = pathlib.Path(__file__).resolve().parent.parent / "presets" / f"{sys.argv[1]}.ini"
    target = pathlib.Path(sys.argv[2])
    if not target.is_file():
        sys.exit(f"{target} does not exist. Start the game once, so that Tequila makes it.")
    text = target.read_text(encoding="utf-8")
    changed = []
    for line in preset.read_text(encoding="utf-8").splitlines():
        if not line.strip() or line.startswith(";"):
            continue
        key, value = (part.strip() for part in line.split("=", 1))
        text, found = re.subn(rf"(?m)^({re.escape(key)}[ \t]*=[ \t]*)(.*)$", lambda m: m[1] + value, text)
        if found != 1:
            sys.exit(f"Nothing was changed: expected {key} once in {target}, found it {found} times.")
        changed.append(f"{key} = {value}")
    backup = target.with_name(f"{target.name}.{datetime.datetime.now():%Y%m%d-%H%M%S}.bak")
    shutil.copy2(target, backup)
    target.write_text(text, encoding="utf-8")
    print("\n".join(changed))
    print(f"Old settings: {backup}")


main()
