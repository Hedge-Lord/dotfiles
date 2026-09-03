#!/usr/bin/env python3
"""Apply Rectangle settings from a RectangleConfig.json export without the GUI.

RectangleConfig.json is the format produced by Rectangle > Settings > Export.
This writes the scalar prefs and shortcut dicts via `defaults` so Rectangle
picks them up on next launch.
"""
import json
import os
import subprocess
import sys


def main() -> int:
    path = os.path.expanduser(sys.argv[1] if len(sys.argv) > 1 else "RectangleConfig.json")
    with open(path) as f:
        cfg = json.load(f)

    bundle_id = cfg.get("bundleId", "com.knollsoft.Rectangle")

    def dw(args):
        subprocess.run(["defaults", "write", bundle_id, *args], check=False)

    # Scalar defaults: {"key": {"bool"|"int"|"float"|"string": value}}. Empty {} == unset -> skip.
    for key, val in (cfg.get("defaults") or {}).items():
        if not isinstance(val, dict) or not val:
            continue
        if "bool" in val:
            dw([key, "-bool", "true" if val["bool"] else "false"])
        elif "int" in val:
            dw([key, "-int", str(val["int"])])
        elif "float" in val:
            dw([key, "-float", str(val["float"])])
        elif "string" in val:
            dw([key, "-string", str(val["string"])])

    # Shortcuts: {"key": {"keyCode": int, "modifierFlags": int}}
    for key, sc in (cfg.get("shortcuts") or {}).items():
        if isinstance(sc, dict) and "keyCode" in sc and "modifierFlags" in sc:
            dw([
                key, "-dict",
                "keyCode", "-int", str(sc["keyCode"]),
                "modifierFlags", "-int", str(sc["modifierFlags"]),
            ])

    print(f"Applied Rectangle settings from {path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
