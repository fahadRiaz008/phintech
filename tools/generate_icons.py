"""Generate Phintech app icons from assets/images/phintech_logo.jpeg.
Run: python3 tools/generate_icons.py  (needs Pillow)"""
from PIL import Image
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
logo = Image.open(os.path.join(ROOT, "assets/images/phintech_logo.jpeg")).convert("RGB")

def icon(size, pad_ratio=0.10, transparent=False):
    bg = (0, 0, 0, 0) if transparent else (255, 255, 255, 255)
    canvas = Image.new("RGBA", (size, size), bg)
    inner = int(size * (1 - 2 * pad_ratio))
    img = logo.copy()
    img.thumbnail((inner, inner), Image.LANCZOS)
    if transparent:
        # make near-white transparent for adaptive foreground
        rgba = img.convert("RGBA")
        px = rgba.load()
        for y in range(rgba.height):
            for x in range(rgba.width):
                r, g, b, a = px[x, y]
                if r > 242 and g > 242 and b > 242:
                    px[x, y] = (r, g, b, 0)
        img = rgba
    canvas.paste(img, ((size - img.width) // 2, (size - img.height) // 2), img if img.mode == "RGBA" else None)
    return canvas

def save(img, rel):
    path = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    print(rel, img.size)

for name, size in [("mdpi",48),("hdpi",72),("xhdpi",96),("xxhdpi",144),("xxxhdpi",192)]:
    save(icon(size), f"android/app/src/main/res/mipmap-{name}/ic_launcher.png")
    save(icon(size*2, 0.16, True), f"android/app/src/main/res/mipmap-{name}/ic_launcher_foreground.png")

ios = [20,29,40,60,76,83.5]
for s in ios:
    for scale in (1,2,3):
        px = int(round(s*scale))
        if px > 1024: continue
        save(icon(px).convert("RGB"), f"ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-{s}x{s}@{scale}x.png")
save(icon(1024).convert("RGB"), "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png")

save(icon(64), "web/favicon.png")
save(icon(192), "web/icons/Icon-192.png")
save(icon(512), "web/icons/Icon-512.png")
save(icon(192, 0.20), "web/icons/Icon-maskable-192.png")
save(icon(512, 0.20), "web/icons/Icon-maskable-512.png")
save(icon(1024), "assets/images/app_icon_1024.png")
print("done")
