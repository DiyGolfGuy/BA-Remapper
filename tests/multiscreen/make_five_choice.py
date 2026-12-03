"""Make tests/fixtures/gspro/relief-nopenalty-five.jpg from Bruce's real
penalty-area screenshots (2026-12-02).

A customer's projector showed GSPro's "PENALTY AREA - NO PENALTY" list with
FIVE choices: 1 LATERAL DROP (+1), 2 PLAY IT AS IT LIES (no penalty,
highlighted), 3 FLAG LINE (+1), 4 REHIT (+1), 5 MULLIGAN (no stroke). There is
no screenshot of that list yet, only a phone photo. This builds one from
relief-penalty-flagline.jpg (card 2 highlighted) and relief-penalty-lateral.jpg
(FLAG LINE grey): the real cards are kept, the panel gets a fifth card, the
grey cards are renumbered, and the highlighted card's words are drawn in
(PLAY IT AS IT LIES, its detail line, a green NO PENALTY badge). Only the
drawn words are not GSPro's own: replace this picture with a real screenshot
of that list when one comes.

    python3 tests/multiscreen/make_five_choice.py
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

FIX = Path(__file__).resolve().parents[1] / "fixtures" / "gspro"
BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
SANS = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"

PITCH = 149          # card to card on these screenshots (4K)
PANEL_RIGHT = 790    # the panel's right edge, with a little margin
# card blocks (top of card to top of the next) on relief-penalty-flagline
BLOCKS = [(335, 484), (484, 633), (633, 782), (782, 931)]
CIRCLE = (93, 74)    # number circle: middle x, middle y below the block top


def text_box(draw, xy, text, font, fill, squeeze=1.0, base=None):
    """Draw text, squeezed across (GSPro's title face is condensed)."""
    l, t, r, b = font.getbbox(text)
    w, h = r - l, b - t
    tile = Image.new("RGBA", (w + 4, h + 4), (0, 0, 0, 0))
    ImageDraw.Draw(tile).text((2 - l, 2 - t), text, font=font, fill=fill)
    if squeeze != 1.0:
        tile = tile.resize((max(1, int(tile.width * squeeze)), tile.height), Image.LANCZOS)
    base.alpha_composite(tile, xy)
    return tile.width


def renumber(img, top, digit):
    """Paint a grey card's number circle over and write a new number."""
    cx, cy = CIRCLE[0], top + CIRCLE[1]
    px = img.getpixel((cx - 18, cy))      # the circle's own grey, beside the digit
    d = ImageDraw.Draw(img)
    d.ellipse((cx - 22, cy - 22, cx + 22, cy + 22), fill=px)
    f = ImageFont.truetype(SANS, 30)
    l, t, r, b = f.getbbox(digit)
    d.text((cx - (r - l) / 2 - l, cy - (b - t) / 2 - t), digit, font=f, fill=(214, 220, 230, 255))


def main():
    base = Image.open(FIX / "relief-penalty-flagline.jpg").convert("RGBA")
    lat = Image.open(FIX / "relief-penalty-lateral.jpg").convert("RGBA")
    W, H = base.size
    out = base.copy()
    # everything under the fourth card, inside the panel's column, moves
    # down one card: the panel's bottom edge and the ground below it
    below = base.crop((0, BLOCKS[3][1], PANEL_RIGHT, H - PITCH))
    out.paste(below, (0, BLOCKS[3][1] + PITCH))
    # 1 LATERAL DROP (grey) stays; 2 = the highlighted card, words redrawn
    hi = base.crop((0, BLOCKS[1][0], PANEL_RIGHT, BLOCKS[1][1]))
    # 3 FLAG LINE, grey: card 2 of the Lateral screenshot (2 px left there)
    fl = lat.crop((-2, BLOCKS[1][0] + 1, PANEL_RIGHT - 2, BLOCKS[1][1] + 1))
    # 4 REHIT and 5 MULLIGAN: cards 3 and 4 of the base, one card lower
    rh = base.crop((0, BLOCKS[2][0], PANEL_RIGHT, BLOCKS[2][1]))
    mu = base.crop((0, BLOCKS[3][0], PANEL_RIGHT, BLOCKS[3][1]))
    for k, card in ((2, fl), (3, rh), (4, mu)):
        out.paste(card, (0, BLOCKS[0][0] + k * PITCH))
    renumber(out, BLOCKS[0][0] + 2 * PITCH, "3")
    renumber(out, BLOCKS[0][0] + 3 * PITCH, "4")
    renumber(out, BLOCKS[0][0] + 4 * PITCH, "5")
    # the highlighted card: its words painted over in its own blue
    out.paste(hi, (0, BLOCKS[1][0]))
    top = BLOCKS[1][0]
    d = ImageDraw.Draw(out)
    blue = out.getpixel((300, top + 120))
    d.rectangle((140, top + 22, 740 - 20, top + 128), fill=blue)
    text_box(d, (143, top + 36), "PLAY IT AS IT LIES", ImageFont.truetype(BOLD, 44), (255, 255, 255, 255), squeeze=0.62, base=out)
    text_box(d, (145, top + 88), "Rough  ·  62 yd to pin", ImageFont.truetype(SANS, 27), (186, 197, 214, 255), base=out)
    # NO PENALTY badge: the shape of MULLIGAN's NO STROKE badge (card 5)
    mtop = BLOCKS[0][0] + 4 * PITCH
    badge = out.crop((556, mtop + 60, 720, mtop + 100))
    green = badge.getpixel((6, 20))
    bw = 190
    d.rounded_rectangle((720 - bw, top + 54, 718, top + 92), radius=5, fill=green)
    text_box(d, (720 - bw + 12, top + 62), "NO PENALTY", ImageFont.truetype(BOLD, 21), (255, 255, 255, 255), base=out)
    out.convert("RGB").save(FIX / "relief-nopenalty-five.jpg", quality=92, subsampling=0)
    print("wrote", FIX / "relief-nopenalty-five.jpg", out.size)


if __name__ == "__main__":
    main()
