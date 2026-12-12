"""Contact sheet of rendered stills.

    python tools/sheet.py stills/a stills/sheet_a.jpg
Collects every stills/a_*.jpg (or stills/a*.jpg), labels the frame numbers, tiles 4 wide.
"""
import glob
import os
import sys

from PIL import Image, ImageDraw, ImageFont


def main():
    prefix = sys.argv[1] if len(sys.argv) > 1 else "stills"
    out = sys.argv[2] if len(sys.argv) > 2 else "stills/sheet.jpg"
    files = sorted(glob.glob(prefix + "_*.jpg")) or sorted(glob.glob(prefix + "*.jpg"))
    if not files:
        sys.exit(f"no files matching {prefix}_*.jpg")
    cols = 4
    tw, th = 270, 480
    rows = (len(files) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * tw, rows * (th + 22)), "#101014")
    d = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("arial.ttf", 16)
    except Exception:
        font = ImageFont.load_default()
    for i, f in enumerate(files):
        im = Image.open(f).convert("RGB").resize((tw, th), Image.LANCZOS)
        x, y = (i % cols) * tw, (i // cols) * (th + 22)
        sheet.paste(im, (x, y))
        name = os.path.basename(f).replace(".jpg", "")
        d.text((x + 6, y + th + 3), name, fill="#e8e6e0", font=font)
    os.makedirs(os.path.dirname(out) or ".", exist_ok=True)
    sheet.save(out, quality=90)
    print(f"wrote {out}  ({len(files)} stills)")


if __name__ == "__main__":
    main()
