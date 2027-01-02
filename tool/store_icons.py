#!/usr/bin/env python3
"""Derive every icon file from one 1024 px render.

The artwork comes from the image model; this script only resizes and pads it, so
a phone can never show a different mark from the store. It writes:

- assets/icon/icon_foreground.png  the mark at 66% on a transparent 1024 canvas
  (the adaptive-icon safe zone, so no launcher shape clips it)
- fastlane/metadata/android/<lang>/images/icon.png  512x512 Play listing icon

Android mipmaps and the iOS appiconset are written by flutter_launcher_icons,
which reads the same 1024 file.

Usage: python3 tool/store_icons.py
"""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets" / "icon" / "icon.png"
FOREGROUND = ROOT / "assets" / "icon" / "icon_foreground.png"
PLAY_DIRS = [
    ROOT / "fastlane" / "metadata" / "android" / "ar-SA" / "images",
    ROOT / "fastlane" / "metadata" / "android" / "en-US" / "images",
]


def main() -> None:
    if not SOURCE.exists():
        raise SystemExit(f"missing {SOURCE}")
    art = Image.open(SOURCE).convert("RGBA")
    if art.size != (1024, 1024):
        art = art.resize((1024, 1024), Image.LANCZOS)

    # Adaptive foreground: the mark at 66%, centred, on transparency.
    inner = int(1024 * 0.66)
    mark = art.resize((inner, inner), Image.LANCZOS)
    canvas = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    offset = (1024 - inner) // 2
    canvas.paste(mark, (offset, offset), mark)
    canvas.save(FOREGROUND)

    for d in PLAY_DIRS:
        d.mkdir(parents=True, exist_ok=True)
        play = art.resize((512, 512), Image.LANCZOS).convert("RGB")
        play.save(d / "icon.png")

    print("wrote", FOREGROUND.relative_to(ROOT))
    for d in PLAY_DIRS:
        print("wrote", (d / "icon.png").relative_to(ROOT))


if __name__ == "__main__":
    main()
