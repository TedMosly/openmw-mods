"""Render the Wayfinder interface textures at their native resolution."""

# Generates Wayfinder UI icons (white on transparent, 32-bit TGA). Run: uv run --with pillow gen_icons.py
# <outdir>
from __future__ import annotations

import random
import sys
from pathlib import Path
from typing import TYPE_CHECKING

from PIL import Image, ImageDraw, ImageFilter

if TYPE_CHECKING:
    from collections.abc import Sequence

STRIP_BOTTOM = 31

out = sys.argv[1]
S = 4


def canvas(w: int, h: int) -> Image.Image:
    """Create a transparent canvas at the supersampling scale."""
    return Image.new("RGBA", (w * S, h * S), (255, 255, 255, 0))


def save(img: Image.Image, name: str, w: int, h: int) -> None:
    """Downsample an icon and write the uncompressed TGA."""
    img = img.resize((w, h), Image.Resampling.LANCZOS)
    img.save(Path(out) / name, format="TGA", rle=False)


W = (255, 255, 255, 255)
C = (255, 255, 255, 0)


def poly(
    d: ImageDraw.ImageDraw, pts: Sequence[tuple[float, float]], fill: tuple[int, int, int, int] = W
) -> None:
    """Fill a polygon in logical icon coordinates."""
    d.polygon([(x * S, y * S) for x, y in pts], fill=fill)


def outlined(im: Image.Image, name: str, size: tuple[int, int], grow: int = 3, shrink: float = 0.86) -> None:
    """Add a dark contour so tinted markers remain visible on light backgrounds."""
    w, h = size
    # white shape + dark outline so tinted markers stay legible over any background
    sw, sh = im.size
    inner = im.resize((int(sw * shrink), int(sh * shrink)), Image.Resampling.LANCZOS)
    big = Image.new("RGBA", im.size, (255, 255, 255, 0))
    big.paste(inner, ((sw - inner.width) // 2, (sh - inner.height) // 2), inner)
    a = big.split()[3].filter(ImageFilter.MaxFilter(grow * S * 2 // 2 * 2 + 1))
    dark = Image.new("RGBA", im.size, (0, 0, 0, 255))
    dark.putalpha(a.point(lambda v: int(v * 0.9)))
    dark.alpha_composite(big)
    save(dark, name, w, h)


# door: arched door with knob
im = canvas(64, 64)
d = ImageDraw.Draw(im)
d.rectangle([10 * S, 20 * S, 38 * S, 46 * S], fill=W)
d.pieslice([10 * S, 4 * S, 38 * S, 36 * S], 180, 360, fill=W)
d.rectangle([17 * S, 18 * S, 31 * S, 40 * S], fill=C)
d.pieslice([17 * S, 11 * S, 31 * S, 25 * S], 180, 360, fill=C)
d.ellipse([27 * S, 29 * S, 30 * S, 32 * S], fill=W)
outlined(
    im.transform(im.size, Image.Transform.AFFINE, (1, 0, -8 * S, 0, 1, -8 * S)), "marker_door.tga", (64, 64)
)

# travel: circle with double arrow cut out
im = canvas(64, 64)
d = ImageDraw.Draw(im)
d.ellipse([2 * S, 2 * S, 46 * S, 46 * S], fill=W)
poly(
    d,
    [(10, 24), (19, 15), (19, 21), (29, 21), (29, 15), (38, 24), (29, 33), (29, 27), (19, 27), (19, 33)],
    fill=C,
)
outlined(
    im.transform(im.size, Image.Transform.AFFINE, (1, 0, -8 * S, 0, 1, -8 * S)), "marker_travel.tga", (64, 64)
)

# dot
im = canvas(16, 16)
d = ImageDraw.Draw(im)
d.ellipse([1 * S, 1 * S, 15 * S, 15 * S], fill=W)
outlined(im, "dot.tga", (16, 16), 2, 0.9)

# carets
im = canvas(32, 16)
d = ImageDraw.Draw(im)
poly(d, [(2, 14), (16, 2), (30, 14), (16, 9)])
outlined(im, "caret_up.tga", (32, 16), 2, 0.9)
im = canvas(32, 16)
d = ImageDraw.Draw(im)
poly(d, [(2, 2), (16, 14), (30, 2), (16, 7)])
outlined(im, "caret_down.tga", (32, 16), 2, 0.9)

# Draw the checkmark for a finished objective.
im = canvas(16, 16)
d = ImageDraw.Draw(im)
poly(d, [(2, 9), (4.5, 6.5), (6.5, 9), (12, 2.5), (14.5, 5), (6.5, 14)])
save(im, "tick.tga", 16, 16)

# action glyphs (16 px, white)
im = canvas(16, 16)
d = ImageDraw.Draw(im)
poly(d, [(2, 6), (9, 6), (9, 2), (14, 8), (9, 14), (9, 10), (2, 10)])
save(im, "act_goto.tga", 16, 16)
im = canvas(16, 16)
d = ImageDraw.Draw(im)
d.rounded_rectangle([1 * S, 2 * S, 15 * S, 11 * S], 3 * S, fill=W)
poly(d, [(4, 10), (4, 15), (9, 10)])
save(im, "act_talk.tga", 16, 16)
im = canvas(16, 16)
d = ImageDraw.Draw(im)
d.line([(3 * S, 3 * S), (13 * S, 13 * S)], fill=W, width=3 * S)
d.line([(13 * S, 3 * S), (3 * S, 13 * S)], fill=W, width=3 * S)
save(im, "act_kill.tga", 16, 16)
im = canvas(16, 16)
d = ImageDraw.Draw(im)
poly(d, [(8, 1), (14, 6), (8, 15), (2, 6)])
save(im, "act_get.tga", 16, 16)
im = canvas(16, 16)
d = ImageDraw.Draw(im)
d.ellipse([2 * S, 2 * S, 14 * S, 14 * S], outline=W, width=2 * S)
d.ellipse([6 * S, 6 * S, 10 * S, 10 * S], fill=W)
save(im, "act_activate.tga", 16, 16)
im = canvas(16, 16)
d = ImageDraw.Draw(im)
d.ellipse([2 * S, 2 * S, 14 * S, 14 * S], outline=W, width=2 * S)
d.line([(8 * S, 4 * S), (8 * S, 8 * S), (11 * S, 10 * S)], fill=W, width=2 * S)
save(im, "act_wait.tga", 16, 16)

im = canvas(16, 16)
d = ImageDraw.Draw(im)
d.rectangle([3 * S, 1 * S, 13 * S, 15 * S], fill=W)
[d.line([(5 * S, y * S), (11 * S, y * S)], fill=C, width=1 * S) for y in (5, 8, 11)]
save(im, "act_note.tga", 16, 16)


# The compass rose repeats on the title seal, watermark and needle. Two-tone
# engraving, supersampled for the in-game 16-32 px sizes.
def diamond(
    d: ImageDraw.ImageDraw, center: tuple[int, int], rx: int, ry: int, color: tuple[int, int, int, int] = W
) -> None:
    """Draw a filled diamond with independent horizontal and vertical radii."""
    x, y = center
    poly(d, [(x, y - ry), (x + rx, y), (x, y + ry), (x - rx, y)], color)


def circle(d: ImageDraw.ImageDraw, r: int, width: float) -> None:
    """Draw a ring centered on the marker."""
    d.ellipse([(32 - r) * S] * 2 + [(32 + r) * S] * 2, outline=W, width=int(width * S))


im = canvas(64, 64)
d = ImageDraw.Draw(im)
circle(d, 22, 3)
for x in (-1, 1):
    for y in (-1, 1):
        poly(d, [(32 + x * 5, 32 + y * 11), (32 + x * 20, 32 + y * 20), (32 + x * 11, 32 + y * 5)])
for a, b in [(31, 9), (10, 30)]:
    diamond(d, (32, 32), a, b)
diamond(d, (32, 32), 8, 12, C)
diamond(d, (32, 32), 4, 6)
save(im, "rose.tga", 64, 64)

im = canvas(64, 64)
d = ImageDraw.Draw(im)
diamond(d, (32, 32), 26, 31)
diamond(d, (32, 32), 16, 20, C)
diamond(d, (32, 32), 8, 11)
outlined(im, "marker.tga", (64, 64), 3, 0.97)

im = canvas(64, 64)
d = ImageDraw.Draw(im)
poly(d, [(32, 61), (9, 18), (32, 3), (55, 18)])
poly(d, [(32, 44), (17, 19), (32, 10), (47, 19)], C)
diamond(d, (32, 22), 7, 9)
outlined(im, "marker_float.tga", (64, 64))

for side, name in [(1, "right"), (-1, "left")]:
    im = canvas(32, 32)
    d = ImageDraw.Draw(im)
    poly(d, [(16 + side * x, y) for x, y in [(-7, 2), (12, 16), (-7, 30), (1, 16)]])
    diamond(d, (10 if side == 1 else 22, 16), 4, 5)
    outlined(im, "arrow_" + name + ".tga", (32, 32), 2, 0.94)

# Engraved, tapered ends on the bearing scale
im = canvas(64, 32)
d = ImageDraw.Draw(im)
poly(d, [(1, 16), (22, 8), (12, 16), (22, 24)])
diamond(d, (25, 16), 8, 8)
diamond(d, (25, 16), 4, 4, C)
poly(d, [(32, 16), (53, 14), (64, 16), (53, 18)])
for name in ("left", "right"):
    save(im, "finial_" + name + ".tga", 64, 32)
    im = im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)

# Alpha masks may stretch horizontally, while the ornaments stay fixed size.
for name in ("strip", "shadow", "wash"):
    im = Image.new("RGBA", (256, 32))
    for x in range(256):
        edge = min(x, 255 - x)
        for y in range(32):
            if name == "strip":
                a = min(1, edge / 32) * (1 if y == 0 else 0.55 if y == STRIP_BOTTOM else 0)
            elif name == "shadow":
                a = min(1, edge / 38) ** 0.8 * min(1, (31 - y) / 9) * (1 - 0.24 * y / 31)
            else:
                a = (1 - x / 256) ** 1.6
            im.putpixel((x, y), (255, 255, 255, round(255 * a)))
    im.save(Path(out) / (name + ".tga"), format="TGA")

# Subtle mottling like worn, dark leather. Deterministic and self-contained.


class LeatherGrain(random.Random):
    """Generate repeatable noise layers for the leather texture."""

    def layer(self, width: int) -> Image.Image:
        """Sample the next octave of grayscale noise."""
        image = Image.new("L", (width, width // 2))
        image.putdata([self.randrange(256) for _ in range(width * width // 2)])
        return image


rng = LeatherGrain(730)
size = (512, 256)
grain = Image.new("L", size, 128)
for w, strength in [(8, 0.48), (32, 0.2), (128, 0.14), (512, 0.07)]:
    layer = rng.layer(w)
    grain = Image.blend(grain, layer.resize(size, Image.Resampling.BICUBIC), strength)
im = Image.new("RGBA", size)
for y in range(256):
    for x in range(512):
        pixel = grain.getpixel((x, y))
        if not isinstance(pixel, int):
            msg = "Expected a grayscale pixel"
            raise TypeError(msg)
        v = (pixel - 128) * 0.15 + 9 * (1 - y / 256) - 5 * (x / 256 - 1) ** 2
        im.putpixel((x, y), (int(24 + v), int(19 + v * 0.8), int(15 + v * 0.55), 255))
im.save(Path(out) / "hide.tga", format="TGA")
