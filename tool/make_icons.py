from PIL import Image, ImageDraw, ImageFont
import os

LIME = (201, 250, 75, 255)
DARK = (7, 8, 10, 255)
SS = 4

def rounded(size, bg, fg, radius_ratio, font_ratio, inset_ratio=0.0):
    S = size * SS
    img = Image.new("RGBA", (S, S), bg)
    d = ImageDraw.Draw(img)
    pad = int(S * inset_ratio)
    box = (pad, pad, S - pad, S - pad)
    r = int((S - 2 * pad) * radius_ratio)
    d.rounded_rectangle(box, radius=r, fill=fg)
    try:
        font = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", int((S - 2*pad) * font_ratio))
    except Exception:
        font = ImageFont.load_default()
    text = "r"
    bbox = d.textbbox((0, 0), text, font=font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    cx = (S - tw) / 2 - bbox[0]
    cy = (S - th) / 2 - bbox[1]
    d.text((cx, cy), text, font=font, fill=bg)
    return img.resize((size, size), Image.LANCZOS)

os.makedirs("web/icons", exist_ok=True)
rounded(512, DARK, LIME, 0.22, 0.62).save("web/icons/Icon-512.png")
rounded(192, DARK, LIME, 0.22, 0.62).save("web/icons/Icon-192.png")
rounded(512, DARK, DARK, 0.22, 0.62, inset_ratio=0.0).save("tmp.png")
# Maskable: dark field, lime tile inside the safe zone
mask = Image.new("RGBA", (512, 512), DARK)
tile = rounded(512, LIME, DARK, 0.24, 0.62)
mask.alpha_composite(tile.resize((352, 352), Image.LANCZOS), (80, 80))
mask.save("web/icons/Icon-maskable-512.png")
mask.resize((192, 192), Image.LANCZOS).save("web/icons/Icon-maskable-192.png")
rounded(64, DARK, LIME, 0.22, 0.62).save("web/favicon.png")
os.remove("tmp.png")
print("icons written")
