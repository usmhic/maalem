"""Draw the app icons, favicon and sharing picture from the logo files in brand/.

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


def draw(name: str, size: int) -> Image.Image:
    png = cairosvg.svg2png(url=str(BRAND / f"{name}.svg"), output_width=size)
    return Image.open(io.BytesIO(png)).convert("RGBA")


def full_square(size: int) -> Image.Image:
    """The icon without its rounded corners: iOS rounds them itself and refuses transparency."""
    background = re.search(r'<rect[^>]* fill="(#[0-9a-f]{6})"', (BRAND / "icon.svg").read_text()).group(1)
    image = Image.new("RGBA", (size, size), background)
    image.alpha_composite(draw("mark", size))
    return image.convert("RGB")


def main() -> None:
    res = Path("android/app/src/main/res")
    for folder, size in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        draw("icon", size).save(res / f"mipmap-{folder}" / "ic_launcher.png")

    icons = Path("ios/Runner/Assets.xcassets/AppIcon.appiconset")
    contents = json.loads((icons / "Contents.json").read_text())
    for image in contents["images"]:
        points = float(image["size"].split("x")[0])
        full_square(round(points * int(image["scale"].rstrip("x")))).save(icons / image["filename"])

    # Shown inside the app, on the blue header and the sign-in screens.
    Path("assets/brand").mkdir(exist_ok=True)
    draw("mark", 256).save("assets/brand/mark.png", optimize=True)
    draw("icon", 256).save("assets/brand/icon.png", optimize=True)

    shutil.copy(BRAND / "icon.svg", WEB / "favicon.svg")
    shutil.copy(BRAND / "mark.svg", WEB / "mark.svg")
    full_square(180).save(WEB / "apple-touch-icon.png")
    draw("social", 1200).convert("RGB").save(WEB / "social.png", optimize=True)


if __name__ == "__main__":
    main()
