#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_IMG="${1:-$ROOT_DIR/AppIcon-Source.jpg}"

if [[ ! -f "$SOURCE_IMG" ]]; then
  echo "ERROR: Source icon not found at $SOURCE_IMG" >&2
  exit 1
fi

python3 - "$SOURCE_IMG" "$ROOT_DIR" <<'PY'
import json
import os
import sys
from PIL import Image, ImageEnhance, ImageOps

src_path = sys.argv[1]
root_dir = sys.argv[2]

img = Image.open(src_path).convert("RGB")
w, h = img.size
side = min(w, h)
left = (w - side) // 2
top = (h - side) // 2
square = img.crop((left, top, left + side, top + side)).resize((1024, 1024), Image.Resampling.LANCZOS)

# 1. Standard (1024x1024, RGB, zero alpha)
standard = square.copy()

# 2. Dark variant (#1C0626 deep aubergine backdrop bias, slightly richer contrast, RGB zero alpha)
dark_base = Image.new("RGB", (1024, 1024), (0x1C, 0x06, 0x26))
dark_blend = Image.blend(square, dark_base, 0.28)
dark = ImageEnhance.Contrast(dark_blend).enhance(1.18)

# 3. Tinted variant (#E89382 peach-rose glaze monochrome luminosity mapping, RGB zero alpha)
gray = ImageOps.grayscale(square)
tinted = ImageOps.colorize(gray, black="#1C0626", mid="#E89382", white="#FAD4C8").convert("RGB")

contents = {
    "images": [
        {
            "filename": "AppIcon-Standard.png",
            "idiom": "universal",
            "platform": "ios",
            "size": "1024x1024"
        },
        {
            "appearances": [
                {"appearance": "luminosity", "value": "dark"}
            ],
            "filename": "AppIcon-Dark.png",
            "idiom": "universal",
            "platform": "ios",
            "size": "1024x1024"
        },
        {
            "appearances": [
                {"appearance": "luminosity", "value": "tinted"}
            ],
            "filename": "AppIcon-Tinted.png",
            "idiom": "universal",
            "platform": "ios",
            "size": "1024x1024"
        }
    ],
    "info": {"author": "xcode", "version": 1}
}

targets = [
    os.path.join(root_dir, "Targets", "MirrieApp", "Resources", "Assets.xcassets"),
    os.path.join(root_dir, "Targets", "MirrieShareExtension", "Resources", "Assets.xcassets"),
]

for assets_dir in targets:
    appicon_dir = os.path.join(assets_dir, "AppIcon.appiconset")
    os.makedirs(appicon_dir, exist_ok=True)
    with open(os.path.join(assets_dir, "Contents.json"), "w", encoding="utf-8") as f:
        json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)
        f.write("\n")
    standard.save(os.path.join(appicon_dir, "AppIcon-Standard.png"), format="PNG", optimize=True)
    dark.save(os.path.join(appicon_dir, "AppIcon-Dark.png"), format="PNG", optimize=True)
    tinted.save(os.path.join(appicon_dir, "AppIcon-Tinted.png"), format="PNG", optimize=True)
    with open(os.path.join(appicon_dir, "Contents.json"), "w", encoding="utf-8") as f:
        json.dump(contents, f, indent=2)
        f.write("\n")

    # Verify zero alpha & 1024x1024
    for fname in ("AppIcon-Standard.png", "AppIcon-Dark.png", "AppIcon-Tinted.png"):
        check = Image.open(os.path.join(appicon_dir, fname))
        assert check.size == (1024, 1024), f"{fname} size mismatch: {check.size}"
        assert check.mode == "RGB", f"{fname} has alpha or unexpected mode: {check.mode}"

widgets_assets = os.path.join(root_dir, "Targets", "MirrieWidgets", "Resources", "Assets.xcassets")
os.makedirs(widgets_assets, exist_ok=True)
with open(os.path.join(widgets_assets, "Contents.json"), "w", encoding="utf-8") as f:
    json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)
    f.write("\n")

print("Generated zero-alpha 1024x1024 Standard, Dark (#1C0626), and Tinted (#E89382) AppIcon assets for MirrieApp and MirrieShareExtension.")
PY
