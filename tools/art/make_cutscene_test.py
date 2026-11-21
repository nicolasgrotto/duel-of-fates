"""Provisional cutscene layers (AT-76): flat bands and silhouettes on the 640x360 grid, plus margin for camera travel."""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / "assets" / "cutscenes" / "test"
SIZE = (704, 396)
PANELS = (
    ("#0b1020", "#16203a", "#2a3a5e", "#7fe4ff"),
    ("#160c14", "#2a1622", "#46243a", "#ff8a5c"),
    ("#0c1410", "#15261c", "#244032", "#b8f07a"),
)


def far(colors):
    image = Image.new("RGBA", SIZE, colors[0])
    pen = ImageDraw.Draw(image)
    for band in range(6):
        pen.rectangle((0, 40 + band * 26, SIZE[0], 52 + band * 26), fill=colors[1])
    pen.ellipse((420, 40, 560, 180), outline=colors[3], width=3)
    return image


def middle(colors):
    image = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    pen = ImageDraw.Draw(image)
    for index, x in enumerate(range(0, SIZE[0], 88)):
        height = 120 + (index * 37) % 90
        pen.rectangle((x, SIZE[1] - height, x + 70, SIZE[1]), fill=colors[2])
    return image


def front(colors):
    image = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    pen = ImageDraw.Draw(image)
    pen.rectangle((0, SIZE[1] - 40, SIZE[0], SIZE[1]), fill=colors[1])
    pen.polygon(((300, 356), (316, 270), (330, 250), (344, 270), (360, 356)), fill="#05070d")
    pen.line(((344, 286), (404, 226)), fill=colors[3], width=3)
    return image


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for index, colors in enumerate(PANELS):
        for name, painter in (("far", far), ("middle", middle), ("front", front)):
            painter(colors).save(OUTPUT / f"panel_{index + 1}_{name}.png")
    print(f"{len(PANELS) * 3} camadas em {OUTPUT}")


if __name__ == "__main__":
    main()
