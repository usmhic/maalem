"""Draw the app icons, start screens, favicon and sharing picture from the logo files in brand/.

Run from apps/mobile, with the Cairo library installed on the machine:

    uv run --no-project --with cairosvg --with pillow python tool/make_icons.py
"""

import io
import json
import re
import shutil
from pathlib import Path

import cairosvg
from PIL import Image

BRAND = Path("../../brand")
WEB = Path("../web/static")
RES = Path("android/app/src/main/res")
ASSETS = Path("ios/Runner/Assets.xcassets")

# blue700 and blue900 in lib/theme.dart: behind the logo by day and by night.
DAY, NIGHT = "#233f94", "#16265c"


def draw(name: str, size: int, ground: str = DAY) -> Image.Image:
    """A logo file. The joints of the mark take the colour it stands on."""
    svg = (BRAND / f"{name}.svg").read_text().replace(DAY, ground)
    return Image.open(io.BytesIO(cairosvg.svg2png(svg.encode(), output_width=size))).convert("RGBA")


def full_square(size: int, ground: str = DAY) -> Image.Image:
    """The icon without its rounded corners: iOS rounds them itself and refuses transparency."""
    image = Image.new("RGBA", (size, size), ground)
    image.alpha_composite(draw("mark", size, ground))
    return image.convert("RGB")


def android() -> None:
    for folder, size in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        draw("icon", size).save(RES / f"mipmap-{folder}" / "ic_launcher.png")

    # The same mark as Android's own kind of drawing, sharp at any size.
    svg = (BRAND / "mark.svg").read_text()
    rods = re.findall(r'<path stroke="(#ffc533|#fff)" d="([^"]+)"', svg)
    width = re.search(r'<g fill="none" stroke-width="([\d.]+)"', svg).group(1)
    pins = re.findall(r'<circle cx="([\d.]+)" cy="([\d.]+)" r="([\d.]+)"', svg)
    notches = re.search(r'<path stroke="#233f94" stroke-width="([\d.]+)" d="([^"]+)"', svg)

    def rod(colour: str, path: str, alpha: str = "1") -> str:
        return (
            f'<path android:pathData="{path}" android:strokeAlpha="{alpha}" android:strokeColor="{colour}" '
            f'android:strokeLineCap="round" android:strokeLineJoin="round" android:strokeWidth="{width}" />'
        )

    ground = "@color/brand_ground"
    mark = [rod(colour, path) for colour, path in rods]
    mark += [
        f'<path android:fillColor="{ground}" '
        f'android:pathData="M{float(x) - float(r)},{y}a{r},{r} 0 1,0 {2 * float(r)},0a{r},{r} 0 1,0 -{2 * float(r)},0" />'
        for x, y, r in pins
    ]
    mark.append(
        f'<path android:pathData="{notches[2]}" android:strokeColor="{ground}" android:strokeWidth="{notches[1]}" />'
    )
    # In one colour, the yellow part of the rule is the lighter one.
    yellow = "L".join(path[1:] if i else path for i, path in enumerate(p.split("L")[0] for c, p in rods if c == "#ffc533"))
    yellow += "L" + [p for c, p in rods if c == "#ffc533"][-1].split("L")[1]
    mono = [rod("#FFFFFF", yellow, "0.6")] + [rod("#FFFFFF", path) for colour, path in rods if colour == "#fff"]
    for name, shapes in {"brand_mark": mark, "brand_mark_mono": mono}.items():
        lines = "\n        ".join(shapes)
        # Android may cut a third off the picture's edges, so the 64 units of the mark sit in the middle of 96.
        (RES / "drawable" / f"{name}.xml").write_text(
            f"""<?xml version="1.0" encoding="utf-8"?>
<!-- Drawn from brand/mark.svg by tool/make_icons.py. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="96"
    android:viewportHeight="96">
    <group android:translateX="16" android:translateY="16">
        {lines}
    </group>
</vector>
"""
        )


def write_contents(folder: Path, key: str, items: list[dict]) -> None:
    folder.mkdir(exist_ok=True)
    (folder / "Contents.json").write_text(
        json.dumps({key: items, "info": {"author": "xcode", "version": 1}}, indent=2) + "\n"
    )


def look(value: str) -> dict:
    return {"appearances": [{"appearance": "luminosity", "value": value}]}


def ios() -> None:
    icons = ASSETS / "AppIcon.appiconset"
    icons.mkdir(exist_ok=True)
    base = {"idiom": "universal", "platform": "ios", "size": "1024x1024"}
    full_square(1024).save(icons / "icon.png", optimize=True)
    full_square(1024, NIGHT).save(icons / "icon-dark.png", optimize=True)
    # iOS lays the person's own colour over this one.
    full_square(1024, "#000000").convert("L").save(icons / "icon-tinted.png", optimize=True)
    write_contents(
        icons,
        "images",
        [
            {**base, "filename": "icon.png"},
            {**base, "filename": "icon-dark.png", **look("dark")},
            {**base, "filename": "icon-tinted.png", **look("tinted")},
        ],
    )

    start = ASSETS / "LaunchImage.imageset"
    images = []
    for suffix, ground, extra in [("", DAY, {}), ("-dark", NIGHT, look("dark"))]:
        for scale in (1, 2, 3):
            name = f"mark{suffix}@{scale}x.png"
            draw("mark", 160 * scale, ground).save(start / name, optimize=True)
            images.append({"idiom": "universal", "filename": name, "scale": f"{scale}x", **extra})
    write_contents(start, "images", images)

    def colour(value: str) -> dict:
        red, green, blue = (f"0x{value[i : i + 2].upper()}" for i in (1, 3, 5))
        parts = {"red": red, "green": green, "blue": blue, "alpha": "1.000"}
        return {"idiom": "universal", "color": {"color-space": "srgb", "components": parts}}

    write_contents(ASSETS / "LaunchBackground.colorset", "colors", [colour(DAY), {**colour(NIGHT), **look("dark")}])


def main() -> None:
    android()
    ios()

    # Shown inside the app: on the start screen, the blue header and the sign-in screens.
    assets = Path("assets/brand")
    assets.mkdir(exist_ok=True)
    draw("mark", 480).save(assets / "mark.png", optimize=True)
    draw("mark", 480, NIGHT).save(assets / "mark_night.png", optimize=True)
    draw("icon", 256).save(assets / "icon.png", optimize=True)

    shutil.copy(BRAND / "icon.svg", WEB / "favicon.svg")
    shutil.copy(BRAND / "mark.svg", WEB / "mark.svg")
    full_square(180).save(WEB / "apple-touch-icon.png")
    draw("social", 1200).convert("RGB").save(WEB / "social.png", optimize=True)


if __name__ == "__main__":
    main()
