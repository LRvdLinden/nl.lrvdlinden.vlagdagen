#!/usr/bin/env python3
"""Favicons, app-iconen en OG-afbeeldingen (1200x630) voor website/dist/. Draai na build.mjs."""
import base64, io, json, os, pathlib
from PIL import Image
from playwright.sync_api import sync_playwright

ROOT = pathlib.Path(__file__).resolve().parent
DIST = ROOT / "dist"
FONTS = ROOT / "assets" / "fonts"
SITES = json.loads((DIST / "og.json").read_text())


def icons(icon_path, out):
    src = Image.open(icon_path).convert("RGB")
    (out / "assets").mkdir(parents=True, exist_ok=True)
    src.resize((180, 180), Image.LANCZOS).save(out / "apple-touch-icon.png", optimize=True)
    src.resize((32, 32), Image.LANCZOS).save(out / "favicon-32x32.png", optimize=True)
    src.save(out / "favicon.ico", sizes=[(16, 16), (32, 32), (48, 48)])
    for s in (96, 192, 512):
        src.resize((s, s), Image.LANCZOS).save(out / "assets" / f"icon-{s}.png", optimize=True)


def font(name):
    return base64.b64encode((FONTS / name).read_bytes()).decode()


def wave_stripes(colors, vertical, w, h, x0, y0, amp=14, waves=1.3):
    """SVG-paden voor een wapperende vlag: banen volgen een sinus, sterker naar het uiteinde."""
    import math
    parts = []
    n = 120
    def off(x):
        p = x / w
        return amp * p * math.sin(p * math.pi * 2 * waves - 0.6)
    if vertical:
        for i, c in enumerate(colors):
            xa, xb = w * i / 3, w * (i + 1) / 3
            top = [(x0 + xa + (xb - xa) * k / n, y0 + off(xa + (xb - xa) * k / n)) for k in range(n + 1)]
            bot = [(x, y + h) for x, y in reversed(top)]
            d = "M" + " L".join(f"{x:.1f},{y:.1f}" for x, y in top + bot) + "Z"
            parts.append(f'<path d="{d}" fill="{c}"/>')
    else:
        for i, c in enumerate(colors):
            top = [(x0 + w * k / n, y0 + h * i / 3 + off(w * k / n)) for k in range(n + 1)]
            bot = [(x, y + h / 3 + 0.6) for x, y in reversed(top)]
            d = "M" + " L".join(f"{x:.1f},{y:.1f}" for x, y in top + bot) + "Z"
            parts.append(f'<path d="{d}" fill="{c}"/>')
    # schaduwplooien
    for k in range(n):
        import math as m
        p = k / n
        shade = m.cos(p * m.pi * 2 * waves - 0.6) * 0.16 * min(1, p * 3)
        x = x0 + w * p
        col = f"rgba(255,255,255,{shade*0.35:.3f})" if shade > 0 else f"rgba(0,0,0,{-shade*0.6:.3f})"
        parts.append(f'<rect x="{x:.1f}" y="{y0 + off(w*p) :.1f}" width="{w/n+1.2:.1f}" height="{h}" fill="{col}"/>')
    return "".join(parts)


def og_html(s):
    be = s["site"] == "be"
    icon = base64.b64encode(pathlib.Path(s["icon"]).read_bytes()).decode()
    if be:
        top, bottom, gold, glow, dot = "#2A2E3A", "#0D1018", "#FDDA24", "rgba(253,218,36,.18)", "#EF3340"
        flag = wave_stripes(["#1A1A1A", "#FDDA24", "#EF3340"], True, 300, 260, 0, 0)
        pennant = ""
    else:
        top, bottom, gold, glow, dot = "#1D3863", "#0F1829", "#FFBD14", "rgba(52,99,174,.6)", "#AE1C28"
        flag = wave_stripes(["#AE1C28", "#FFFFFF", "#21468B"], False, 330, 220, 0, 64)
        pennant = '<path d="M0,10 C120,2 240,30 360,22 L360,30 C240,40 120,52 0,52Z" fill="#FF6600"/>'
    return f"""<!doctype html><html><head><meta charset="utf-8"><style>
@font-face{{font-family:F;font-weight:700;src:url(data:font/woff2;base64,{font('fraunces-latin-700-normal.woff2')}) format('woff2')}}
@font-face{{font-family:I;font-weight:500;src:url(data:font/woff2;base64,{font('inter-latin-500-normal.woff2')}) format('woff2')}}
@font-face{{font-family:I;font-weight:700;src:url(data:font/woff2;base64,{font('inter-latin-700-normal.woff2')}) format('woff2')}}
*{{margin:0;box-sizing:border-box}}
body{{width:1200px;height:630px;overflow:hidden;color:#fff;font-family:I;
background:radial-gradient(ellipse at 88% 0%,{glow},transparent 60%),linear-gradient(180deg,{top},{bottom});position:relative}}
.l{{position:absolute;left:84px;top:78px;width:640px}}
.app{{display:flex;align-items:center;gap:18px;font-family:F;font-size:34px}}
.app img{{width:84px;height:84px;border-radius:19px;box-shadow:0 10px 30px rgba(0,0,0,.35)}}
h1{{font-family:F;font-weight:700;font-size:{'64' if len(s['title'])>26 else '72'}px;line-height:1.02;margin:46px 0 0;letter-spacing:-.01em}}
.ans{{font-family:F;font-weight:700;color:{gold};font-size:118px;line-height:1;margin-top:8px;display:flex;align-items:baseline;gap:8px}}
.ans i{{display:inline-block;width:18px;height:18px;border-radius:50%;background:{dot}}}
p.sub{{font-size:25px;color:rgba(255,255,255,.8);margin-top:18px;line-height:1.35}}
.dom{{position:absolute;left:84px;bottom:56px;font-weight:700;font-size:22px;letter-spacing:.14em;text-transform:uppercase;color:{gold}}}
.pole{{position:absolute;left:800px;top:60px;width:10px;height:600px;border-radius:5px;background:linear-gradient(90deg,#fff,#c5ccd8)}}
.knob{{position:absolute;left:795px;top:44px;width:20px;height:20px;border-radius:50%;background:{gold};box-shadow:0 0 22px {gold}}}
svg{{position:absolute;left:810px;top:76px;overflow:visible;filter:drop-shadow(0 18px 30px rgba(0,0,0,.35))}}
</style></head><body>
<div class="l"><div class="app"><img src="data:image/png;base64,{icon}">{s['appName']}</div>
<h1>{s['title']}</h1><div class="ans">{'Oui' if s['lang']=='fr' else 'Ja'}<i></i></div><p class="sub">{s['sub']}</p></div>
<div class="dom">{s['host']}</div>
<span class="pole"></span><span class="knob"></span>
<svg width="360" height="300" viewBox="0 0 360 300">{pennant}{flag}</svg>
</body></html>"""


def save_png(png_bytes, dest):
    img = Image.open(io.BytesIO(png_bytes)).convert("RGB")
    img.save(dest, optimize=True)
    if dest.stat().st_size > 290_000:  # kleiner maken met een palet als het te groot is
        img.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.FLOYDSTEINBERG).save(dest, optimize=True)


done = set()
with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page(viewport={"width": 1200, "height": 630}, device_scale_factor=1)
    for s in SITES:
        out = DIST / s["dir"]
        if s["dir"] not in done:
            icons(s["icon"], out)
            done.add(s["dir"])
        (out / "og").mkdir(exist_ok=True)
        page.set_content(og_html(s))
        page.wait_for_timeout(250)
        dest = out / "og" / f"home-{s['lang']}.png"
        save_png(page.screenshot(type="png"), dest)
        print(dest.relative_to(DIST), dest.stat().st_size // 1024, "KB")
    browser.close()
