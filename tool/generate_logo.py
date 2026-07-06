"""Generate Wheel Studio logo — unique studio-radar mark, 1024x1024 square."""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw

SIZE = 1024
OUT = Path(__file__).resolve().parents[1] / "assets" / "logo.png"

BG = (12, 18, 34)
BG_LIGHT = (22, 32, 58)
CORAL = (255, 107, 74)
MINT = (52, 211, 153)
SKY = (96, 165, 250)
AMBER = (251, 191, 36)
LILAC = (167, 139, 250)
LINE = (235, 240, 255)
CX, CY = 512, 500


def draw_background(draw: ImageDraw.ImageDraw) -> None:
    for y in range(SIZE):
        t = y / SIZE
        r = int(BG[0] + (BG_LIGHT[0] - BG[0]) * t * 0.35)
        g = int(BG[1] + (BG_LIGHT[1] - BG[1]) * t * 0.35)
        b = int(BG[2] + (BG_LIGHT[2] - BG[2]) * t * 0.35)
        draw.line([(0, y), (SIZE, y)], fill=(r, g, b))


def draw_radar_rings(draw: ImageDraw.ImageDraw) -> None:
    for i, alpha in [(280, 38), (220, 55), (160, 72)]:
        draw.ellipse((CX - i, CY - i, CX + i, CY + i), outline=(*LINE, alpha), width=4)


def draw_spokes(draw: ImageDraw.ImageDraw) -> None:
    for angle in range(0, 360, 60):
        rad = math.radians(angle - 90)
        x2 = CX + math.cos(rad) * 250
        y2 = CY + math.sin(rad) * 250
        draw.line([(CX, CY), (x2, y2)], fill=(*LINE, 45), width=3)


def draw_tool_ticks(draw: ImageDraw.ImageDraw) -> None:
    colors = [CORAL, MINT, SKY, AMBER, LILAC, (244, 114, 182)]
    for i, angle in enumerate(range(0, 360, 60)):
        rad = math.radians(angle - 90)
        x = CX + math.cos(rad) * 285
        y = CY + math.sin(rad) * 285
        w, h = 34, 14
        px = x - w / 2
        py = y - h / 2
        draw.rounded_rectangle((px, py, px + w, py + h), radius=7, fill=colors[i % len(colors)])


def draw_center_hub(draw: ImageDraw.ImageDraw) -> None:
    draw.ellipse((CX - 58, CY - 58, CX + 58, CY + 58), fill=BG)
    draw.ellipse((CX - 58, CY - 58, CX + 58, CY + 58), outline=(*LINE, 180), width=5)
    draw.ellipse((CX - 34, CY - 34, CX + 34, CY + 34), fill=CORAL)
    draw.ellipse((CX - 18, CY - 18, CX + 18, CY + 18), fill=(255, 240, 230))


def draw_ws_monogram(draw: ImageDraw.ImageDraw) -> None:
    # Minimal W + S fusion below center
    left = CX - 92
    top = CY + 118
    points_w = [
        (left, top + 70),
        (left + 34, top),
        (left + 68, top + 48),
        (left + 102, top),
        (left + 136, top + 70),
        (left + 112, top + 70),
        (left + 92, top + 24),
        (left + 68, top + 70),
        (left + 44, top + 24),
        (left + 24, top + 70),
    ]
    draw.polygon(points_w, fill=(*LINE, 220))

    sx = CX + 58
    sy = top + 8
    draw.rounded_rectangle((sx, sy, sx + 78, sy + 78), radius=18, outline=(*MINT, 255), width=8)
    draw.line([(sx + 18, sy + 24), (sx + 60, sy + 24)], fill=MINT, width=8)
    draw.arc((sx + 10, sy + 18, sx + 68, sy + 76), start=200, end=340, fill=MINT, width=8)


def draw_corner_marks(draw: ImageDraw.ImageDraw) -> None:
    inset = 72
    length = 54
    corners = [
        (inset, inset, 1, 1),
        (SIZE - inset, inset, -1, 1),
        (SIZE - inset, SIZE - inset, -1, -1),
        (inset, SIZE - inset, 1, -1),
    ]
    for x, y, dx, dy in corners:
        draw.line([(x, y), (x + dx * length, y)], fill=(*LINE, 90), width=4)
        draw.line([(x, y), (x, y + dy * length)], fill=(*LINE, 90), width=4)


def main() -> None:
    img = Image.new("RGBA", (SIZE, SIZE), (*BG, 255))
    draw = ImageDraw.Draw(img, "RGBA")
    draw_background(draw)
    draw_radar_rings(draw)
    draw_spokes(draw)
    draw_tool_ticks(draw)
    draw_center_hub(draw)
    draw_ws_monogram(draw)
    draw_corner_marks(draw)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    img.convert("RGB").save(OUT, format="PNG", optimize=True)
    print(f"Saved unique Wheel Studio logo: {OUT} ({SIZE}x{SIZE})")


if __name__ == "__main__":
    main()
