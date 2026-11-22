from pathlib import Path

from PIL import Image, ImageDraw


OUTPUT = Path(__file__).resolve().parents[2] / "assets" / "side"
PLATE_SIZE = (24, 20)
SURFACE_SIZE = (48, 18)
INK = "#121922"
ARMOR = (
    ("#576879", "#93acbd", "#577d8c"),
    ("#695842", "#b39a73", "#dba960"),
    ("#526a76", "#bdced1", "#689da3"),
    ("#40495f", "#7885a8", "#b090d1"),
    ("#71564a", "#b88b69", "#e8a654"),
    ("#4a5560", "#9fb2c4", "#e2d36a"),
    ("#6a4a3c", "#c08a5e", "#f07f4a"),
    ("#4b4466", "#9b8fc6", "#7fe0d8"),
    ("#3f5a52", "#8ec2b0", "#c9a3f0"),
)
SILHOUETTES = (
    ((0, 8), (6, 2), (17, 2), (23, 8), (20, 16), (3, 16)),
    ((1, 7), (7, 4), (19, 2), (23, 5), (22, 10), (15, 15), (2, 13)),
    ((0, 7), (5, 1), (18, 1), (23, 7), (21, 13), (12, 19), (2, 13)),
    ((0, 8), (4, 4), (8, 4), (8, 0), (16, 0), (16, 4), (20, 4), (23, 8), (18, 16), (5, 16)),
    ((0, 6), (3, 0), (7, 3), (17, 3), (21, 0), (23, 6), (22, 13), (17, 19), (6, 19), (1, 13)),
    ((0, 9), (9, 3), (23, 3), (23, 7), (14, 8), (19, 16), (4, 16)),
    ((1, 8), (6, 1), (12, 4), (18, 1), (23, 8), (19, 18), (5, 18)),
    ((0, 10), (5, 3), (12, 0), (19, 3), (23, 10), (16, 15), (12, 12), (8, 15)),
    ((2, 6), (12, 0), (22, 6), (22, 14), (12, 19), (2, 14)),
)
SURFACES = (
    ("#182a3b", "#273f54", "#719dbe"),
    ("#272a43", "#394461", "#8e9cd5"),
    ("#172b36", "#2c4854", "#70b6b5"),
    ("#38282e", "#543941", "#bc775b"),
    ("#1f262e", "#36414c", "#a3aebb"),
)


def make_plates():
    width, height = PLATE_SIZE
    atlas = Image.new("RGBA", (width * len(ARMOR), height))
    for index, (shade, edge, signal) in enumerate(ARMOR):
        tile = Image.new("RGBA", PLATE_SIZE)
        pen = ImageDraw.Draw(tile)
        pen.polygon(SILHOUETTES[index], fill=shade, outline=INK)
        pen.line(SILHOUETTES[index][1:3], fill=edge, width=2)
        pen.polygon(((4, 8), (12, 6), (20, 8), (17, 12), (6, 12)), fill=INK)
        pen.line(((7, 8), (12, 7), (17, 8)), fill=signal, width=2)
        pen.point((4, 10), fill=edge)
        pen.point((19, 10), fill=edge)
        atlas.paste(tile, (index * width, 0))
    atlas.save(OUTPUT / "enemy_plates.png")


def make_surfaces():
    width, height = SURFACE_SIZE
    atlas = Image.new("RGB", (width, height * len(SURFACES)))
    for index, (shadow, middle, edge) in enumerate(SURFACES):
        tile = Image.new("RGB", SURFACE_SIZE, shadow)
        pen = ImageDraw.Draw(tile)
        pen.rectangle((0, 0, width - 1, 2), fill=edge)
        pen.rectangle((1, 3, width - 2, 10), fill=middle)
        for x in (4, 16, 28, 40):
            pen.line(((x, 6), (x + 4, 6), (x + 1, 10), (x - 3, 10), (x, 6)), fill=shadow, width=1)
            pen.point((x + 8, 5), fill=edge)
            pen.line(((x, 13), (x + 8, 13)), fill=middle, width=1)
        atlas.paste(tile, (0, height * index))
    atlas.save(OUTPUT / "platform_surfaces.png")


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    make_plates()
    make_surfaces()


if __name__ == "__main__":
    main()
