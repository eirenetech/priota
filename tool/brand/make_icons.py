#!/usr/bin/env python3
"""Draws Priota's app icon ("Løkken") for every platform.

The mark is the prototype's loop: two loops that meet, white on a lavender
to violet glass square. One source of truth lives here; run

    python3 tool/brand/make_icons.py

from the repository root to rewrite the SVG sources in docs/brand/ and every
platform icon (macOS, iOS, Android incl. adaptive and themed, Linux). It needs
`rsvg-convert` (librsvg) and Pillow.
"""

from __future__ import annotations

import io
import subprocess
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]

# The loop in a 36 × 36 box (same path as PriotaBrand's _BrandMark).
LOOP = (
    "M18 19C16.1 25.8 8.6 25.5 8.6 20.2C8.6 16 13.1 13.7 18 17"
    "C19.9 10.2 27.4 10.5 27.4 15.8C27.4 20 22.9 22.3 18 19Z"
)
LIGHT = "#e4c8ff"
SMALL_LIGHT = "#b996f2"
DEEP = "#7c4ddb"


def _loop(stroke: float, scale: float = 1.0, color: str = "#fff") -> str:
    """The loop centred in the 36 box, optionally enlarged (small sizes)."""
    t = f"translate(18 18) scale({scale}) translate(-18 -18)"
    return (
        f'<path d="{LOOP}" transform="{t}" fill="none" stroke="{color}" '
        f'stroke-width="{stroke / scale:.3f}" stroke-linecap="round" '
        'stroke-linejoin="round"/>'
    )


def _defs(px: int = 1024) -> str:
    # Few pixels: a deeper start and a fainter sheen keep the white loop
    # readable against the light corner.
    light, sheen = (SMALL_LIGHT, ".18") if px <= 64 else (LIGHT, ".45")
    return (
        "<defs>"
        '<linearGradient id="g" x1="0" y1="0" x2="1" y2="1">'
        f'<stop offset="0" stop-color="{light}"/>'
        f'<stop offset="1" stop-color="{DEEP}"/></linearGradient>'
        '<radialGradient id="h" cx=".3" cy=".2" r=".8">'
        f'<stop offset="0" stop-color="#fff" stop-opacity="{sheen}"/>'
        '<stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>'
        '<filter id="s" x="-20%" y="-20%" width="140%" height="140%">'
        '<feGaussianBlur in="SourceAlpha" stdDeviation=".55"/>'
        '<feOffset dy=".45"/>'
        '<feComponentTransfer><feFuncA type="linear" slope=".32"/>'
        "</feComponentTransfer>"
        "<feMerge><feMergeNode/><feMergeNode in=\"SourceGraphic\"/></feMerge>"
        "</filter>"
        "</defs>"
    )


def _small(px: int) -> tuple[float, float]:
    """Stroke and scale: thicker and larger where pixels are few."""
    if px <= 20:
        return 3.6, 1.18
    if px <= 40:
        return 3.2, 1.1
    if px <= 64:
        return 2.9, 1.05
    return 2.6, 1.0


def svg_square(px: int = 1024, rounded: bool = False) -> str:
    """Full-bleed square (iOS masks it itself) or a rounded tile."""
    stroke, scale = _small(px)
    rx = ' rx="8.2"' if rounded else ""
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 36 36">'
        + _defs(px)
        + f'<rect width="36" height="36"{rx} fill="url(#g)"/>'
        + f'<rect width="36" height="36"{rx} fill="url(#h)"/>'
        + _loop(stroke, scale)
        + "</svg>"
    )


def svg_macos(px: int = 1024) -> str:
    """macOS: the tile is 824/1024 of the canvas, with a soft shadow."""
    stroke, scale = _small(px)
    k = 824 / 1024
    off = 18 * (1 - k)
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 36 36">'
        + _defs(px)
        + f'<g transform="translate({off:.3f} {off:.3f}) scale({k:.5f})">'
        + '<g filter="url(#s)"><rect width="36" height="36" rx="8.2" '
        'fill="url(#g)"/></g>'
        + '<rect width="36" height="36" rx="8.2" fill="url(#h)"/>'
        + _loop(stroke, scale)
        + "</g></svg>"
    )


def svg_linux(px: int = 256) -> str:
    """Linux (hicolor): a rounded tile with a small margin."""
    stroke, scale = _small(px)
    k = 0.92 if px > 32 else 1.0
    off = 18 * (1 - k)
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 36 36">'
        + _defs(px)
        + f'<g transform="translate({off:.3f} {off:.3f}) scale({k:.5f})">'
        + '<rect width="36" height="36" rx="8.2" fill="url(#g)"/>'
        + '<rect width="36" height="36" rx="8.2" fill="url(#h)"/>'
        + _loop(stroke, scale)
        + "</g></svg>"
    )


def render(svg: str, px: int, alpha: bool = True) -> bytes:
    png = subprocess.run(
        ["rsvg-convert", "-w", str(px), "-h", str(px)],
        input=svg.encode(),
        capture_output=True,
        check=True,
    ).stdout
    if alpha:
        return png
    img = Image.open(io.BytesIO(png)).convert("RGBA")
    flat = Image.new("RGB", img.size, LIGHT)
    flat.paste(img, mask=img.split()[3])
    out = io.BytesIO()
    flat.save(out, "PNG")
    return out.getvalue()


def write(path: Path, data: bytes | str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    if isinstance(data, str):
        path.write_text(data)
    else:
        path.write_bytes(data)


def sources() -> None:
    brand = ROOT / "docs/brand"
    write(brand / "priota-icon.svg", svg_square(rounded=True))
    write(brand / "priota-icon-square.svg", svg_square())
    write(brand / "priota-icon-macos.svg", svg_macos())
    write(brand / "priota-mark.svg", (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 36 36">'
        + _loop(2.6, color=DEEP) + "</svg>"))
    write(brand / "priota-icon.png", render(svg_square(512, rounded=True), 512))


def macos() -> None:
    d = ROOT / "macos/Runner/Assets.xcassets/AppIcon.appiconset"
    for px in (16, 32, 64, 128, 256, 512, 1024):
        write(d / f"app_icon_{px}.png", render(svg_macos(px), px))


def ios() -> None:
    import json

    d = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for img in json.loads((d / "Contents.json").read_text())["images"]:
        size = float(img["size"].split("x")[0])
        px = round(size * int(img["scale"].rstrip("x")))
        write(d / img["filename"], render(svg_square(px), px, alpha=False))


ANDROID_DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}

# The adaptive icon's layers are 108 dp; the loop sits in the 72 dp middle,
# at the same size as on the square icon (the 36 box scaled to 72 dp).
ADAPTIVE_GROUP = (
    '<group android:translateX="18" android:translateY="18" '
    'android:scaleX="2" android:scaleY="2">'
    '<path android:pathData="{d}" android:strokeColor="{c}" '
    'android:strokeWidth="2.6" android:strokeLineCap="round" '
    'android:strokeLineJoin="round"/></group>'
)


def _vector(body: str, aapt: bool = False) -> str:
    ns = ' xmlns:aapt="http://schemas.android.com/aapt"' if aapt else ""
    return (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<!-- Generated by tool/brand/make_icons.py -->\n'
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"'
        f"{ns}\n"
        '    android:width="108dp" android:height="108dp"\n'
        '    android:viewportWidth="108" android:viewportHeight="108">\n'
        f"  {body}\n"
        "</vector>\n"
    )


def android() -> None:
    res = ROOT / "android/app/src/main/res"
    for name, k in ANDROID_DENSITIES.items():
        px = round(48 * k)
        write(res / f"mipmap-{name}/ic_launcher.png",
              render(svg_linux(px), px))
    background = (
        '<path android:pathData="M0,0h108v108h-108z">'
        '<aapt:attr name="android:fillColor">'
        '<gradient android:type="linear" android:startX="0" android:startY="0" '
        'android:endX="108" android:endY="108">'
        f'<item android:offset="0" android:color="#FF{LIGHT[1:].upper()}"/>'
        f'<item android:offset="1" android:color="#FF{DEEP[1:].upper()}"/>'
        "</gradient></aapt:attr></path>"
        '<path android:pathData="M0,0h108v108h-108z">'
        '<aapt:attr name="android:fillColor">'
        '<gradient android:type="radial" android:centerX="32" '
        'android:centerY="22" android:gradientRadius="86">'
        '<item android:offset="0" android:color="#8CFFFFFF"/>'
        '<item android:offset="1" android:color="#00FFFFFF"/>'
        "</gradient></aapt:attr></path>"
    )
    write(res / "drawable-v26/ic_launcher_background.xml",
          _vector(background, aapt=True))
    write(res / "drawable-v26/ic_launcher_foreground.xml",
          _vector(ADAPTIVE_GROUP.format(d=LOOP, c="#FFFFFFFF")))
    write(res / "drawable-v26/ic_launcher_monochrome.xml",
          _vector(ADAPTIVE_GROUP.format(d=LOOP, c="#FF000000")))
    write(res / "mipmap-anydpi-v26/ic_launcher.xml", (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<!-- Generated by tool/brand/make_icons.py -->\n'
        '<adaptive-icon xmlns:android='
        '"http://schemas.android.com/apk/res/android">\n'
        '  <background android:drawable="@drawable/ic_launcher_background"/>\n'
        '  <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
        '  <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>\n'
        "</adaptive-icon>\n"))


def linux() -> None:
    d = ROOT / "linux/packaging"
    write(d / "priota.png", render(svg_linux(256), 256))
    for px in (16, 24, 32, 48, 64, 128, 256, 512):
        write(d / f"icons/hicolor/{px}x{px}/apps/priota.png",
              render(svg_linux(px), px))
    write(d / "icons/hicolor/scalable/apps/priota.svg", svg_linux(512))


def lockup() -> None:
    """The icon with the name beside it, for the README and documents."""
    from PIL import ImageDraw, ImageFont

    font = ImageFont.truetype(str(ROOT / "assets/fonts/Manrope-800.ttf"), 132)
    icon = Image.open(io.BytesIO(render(svg_square(176, rounded=True), 176)))
    for name, ink in (("priota-logo.png", "#1d1b20"),
                      ("priota-logo-dark.png", "#f4f1ec")):
        img = Image.new("RGBA", (640, 200), (0, 0, 0, 0))
        img.paste(icon, (12, 12), icon)
        ImageDraw.Draw(img).text((218, 100), "Priota", font=font, fill=ink,
                                 anchor="lm")
        out = io.BytesIO()
        img.save(out, "PNG")
        write(ROOT / "docs/brand" / name, out.getvalue())


if __name__ == "__main__":
    sources()
    lockup()
    macos()
    ios()
    android()
    linux()
    print("Priota icons written.")
