"""A sample logo for an invented "Example University": a shield and a wordmark.

Deliberately generic, so it cannot be mistaken for a real institution.
Writes logo.png (wordmark, wide) and emblem.png (shield only) into the style
folder given on the command line.
"""

import pathlib
import sys

from PIL import Image, ImageDraw, ImageFont

out = pathlib.Path(sys.argv[1])
NAVY, GOLD = (31, 58, 95), (201, 151, 0)
SCALE = 4  # draw large, then shrink, for smooth edges


def shield(size):
    w, h = size
    img = Image.new("RGBA", (w * SCALE, h * SCALE), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    W, H = w * SCALE, h * SCALE
    m = W * 0.06
    # a shield: flat top, straight sides, pointed bottom
    pts = [(m, m), (W - m, m), (W - m, H * 0.55), (W / 2, H - m), (m, H * 0.55)]
    d.polygon(pts, fill=NAVY)
    inner = [
        (m * 2.2, m * 2.2),
        (W - m * 2.2, m * 2.2),
        (W - m * 2.2, H * 0.53),
        (W / 2, H - m * 2.6),
        (m * 2.2, H * 0.53),
    ]
    d.line(inner + [inner[0]], fill=GOLD, width=int(W * 0.035), joint="curve")
    # an open book, in gold
    bx, by, bw, bh = W * 0.27, H * 0.30, W * 0.46, H * 0.22
    d.polygon(
        [(bx, by), (W / 2, by + bh * 0.25), (W / 2, by + bh), (bx, by + bh * 0.75)], fill=GOLD
    )
    d.polygon(
        [(bx + bw, by), (W / 2, by + bh * 0.25), (W / 2, by + bh), (bx + bw, by + bh * 0.75)],
        fill=GOLD,
    )
    return img.resize((w, h), Image.LANCZOS)


emblem = shield((160, 190))
emblem.save(out / "emblem.png")

font_b = ImageFont.truetype("C:/Windows/Fonts/georgiab.ttf", 64)
font_r = ImageFont.truetype("C:/Windows/Fonts/georgia.ttf", 34)
logo = Image.new("RGBA", (760, 200), (0, 0, 0, 0))
logo.paste(emblem, (10, 5), emblem)
d = ImageDraw.Draw(logo)
d.text((190, 32), "Example", font=font_b, fill=NAVY)
d.text((192, 112), "U N I V E R S I T Y", font=font_r, fill=GOLD)
logo = logo.crop(logo.getbbox())
logo.save(out / "logo.png")
print("ok", logo.size, emblem.size)
