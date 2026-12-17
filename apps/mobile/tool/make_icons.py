"""Draw the Maalem mark (docs/images/mark.svg) as app icons for Android and iOS.

Run from apps/mobile with Pillow installed: python3 tool/make_icons.py
It reads the background colour and the glyph outline from the SVG, so the
icons always match it.
"""

import json
import re
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

SVG = Path("../../docs/images/mark.svg")


def subpaths(d: str, scale: float) -> list[list[tuple[float, float]]]:
    """Flatten an SVG path made of M, L, Q and Z commands into polygons."""
    tokens = re.findall(r"[MLQZ]|-?\d+(?:\.\d+)?", d)
    polygons, current, pos, i = [], [], (0.0, 0.0), 0

    def num():
        nonlocal i
        i += 1
        return float(tokens[i - 1]) * scale

    while i < len(tokens):
        cmd = tokens[i]
        i += 1
        if cmd == "M":
            if current:
                polygons.append(current)
            pos = (num(), num())
            current = [pos]
        elif cmd == "L":
            pos = (num(), num())
            current.append(pos)
        elif cmd == "Q":
            (cx, cy), (x, y) = (num(), num()), (num(), num())
            for step in range(1, 13):
                t = step / 12
                current.append(
                    (
                        (1 - t) ** 2 * pos[0] + 2 * (1 - t) * t * cx + t * t * x,
                        (1 - t) ** 2 * pos[1] + 2 * (1 - t) * t * cy + t * t * y,
                    )
                )
            pos = (x, y)
        elif cmd == "Z":
            polygons.append(current)
            current = []
    if current:
        polygons.append(current)
    return polygons


def mark(size: int, *, rounded: bool = True) -> Image.Image:
    svg = SVG.read_text()
    background = re.search(r'<rect[^>]*fill="(#[0-9a-f]{6})"', svg).group(1)
    radius = float(re.search(r'<rect[^>]*rx="([\d.]+)"', svg).group(1))
    d = re.search(r'<path[^>]* d="([^"]+)"', svg).group(1)

    big = size * 4  # draw large, then downscale for smooth edges
    scale = big / 100
    shape = Image.new("L", (big, big), 0)
    ImageDraw.Draw(shape).rounded_rectangle(
        (0, 0, big - 1, big - 1), radius=radius * scale if rounded else 0, fill=255
    )
    glyph = Image.new("L", (big, big), 0)
    for polygon in subpaths(d, scale):  # even-odd fill, so counters stay open
        if len(polygon) < 3:
            continue
        layer = Image.new("L", (big, big), 0)
        ImageDraw.Draw(layer).polygon(polygon, fill=255)
        glyph = ImageChops.logical_xor(glyph.convert("1"), layer.convert("1")).convert("L")

    stroke = re.search(r'<path[^>]*stroke-width="([\d.]+)"', svg)
    if stroke:  # the SVG strokes the outline to make the glyph bolder; do the same
        draw = ImageDraw.Draw(glyph)
        for polygon in subpaths(d, scale):
            if len(polygon) >= 3:
                draw.line([*polygon, polygon[0]], fill=255, width=round(float(stroke.group(1)) * scale), joint="curve")

    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    img.paste(background, (0, 0), shape)
    img.paste((255, 255, 255), (0, 0), glyph)
    return img.resize((size, size), Image.LANCZOS)


def main() -> None:
    res = Path("android/app/src/main/res")
    for folder, size in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        mark(size).save(res / f"mipmap-{folder}" / "ic_launcher.png")

    icons = Path("ios/Runner/Assets.xcassets/AppIcon.appiconset")
    contents = json.loads((icons / "Contents.json").read_text())
    full = mark(1024, rounded=False).convert("RGB")  # iOS rounds the corners and refuses transparency
    for image in contents["images"]:
        points = float(image["size"].split("x")[0])
        pixels = round(points * int(image["scale"].rstrip("x")))
        full.resize((pixels, pixels), Image.LANCZOS).save(icons / image["filename"])

    mark(512).save(SVG.with_name("mark-512.png"))
    mark(180, rounded=False).convert("RGB").save("../web/static/apple-touch-icon.png")


if __name__ == "__main__":
    main()
