#!/usr/bin/env python3
"""Social-media banners voor Vlagdagen (app + vlagdagen.nl), Nederlands.

Gebruik:
  python3 social/build_social.py <fonts-map> <screenshots-map> <uitvoermap>

<fonts-map>       map met Fraunces_700Bold.ttf, Inter_400Regular.ttf, Inter_500Medium.ttf, Inter_700Bold.ttf (mag submappen hebben)
<screenshots-map> ruwe iPhone-screenshots (AppStore/raw/iphone uit branch `screenshots`)
Elke banner wordt als HTML op exact formaat gebouwd en met Playwright naar PNG gerenderd.
"""
import base64
import math
import os
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parent.parent
FONTS, SHOTS, OUT = (Path(a) for a in sys.argv[1:4])
OUT.mkdir(parents=True, exist_ok=True)


def find_font(name):
    for p in FONTS.rglob(name):
        return p
    raise SystemExit(f"Font {name} niet gevonden")


def data_uri(path, mime):
    return f"data:{mime};base64," + base64.b64encode(Path(path).read_bytes()).decode()


ICON = data_uri(ROOT / "Vlagdagen/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png", "image/png")
SHOT = {n: data_uri(SHOTS / f"{n}.png", "image/png") for n in ["01-vandaag-ja", "02-aftellen", "04-agenda", "05-meldingen"]}

CSS_FONTS = "".join(
    f"@font-face{{font-family:'{fam}';font-weight:{w};src:url('{data_uri(find_font(f), 'font/ttf')}') format('truetype');}}"
    for fam, w, f in [
        ("Fraunces", 700, "Fraunces_700Bold.ttf"),
        ("Inter", 400, "Inter_400Regular.ttf"),
        ("Inter", 500, "Inter_500Medium.ttf"),
        ("Inter", 700, "Inter_700Bold.ttf"),
    ]
)

BASE_CSS = CSS_FONTS + """
:root{--navy:#1D3863;--ink:#0F1829;--gold:#FFBD14;--orange:#FF6600;--soft:#C9D3E6}
*{margin:0;padding:0;box-sizing:border-box}
html,body{width:100%;height:100%}
body{font-family:Inter,sans-serif;color:#fff;overflow:hidden;position:relative;
  background:radial-gradient(ellipse at 85% 10%,rgba(52,99,174,.55),transparent 55%),
             radial-gradient(ellipse at 0% 100%,rgba(52,99,174,.45),transparent 60%),
             linear-gradient(180deg,var(--navy),var(--ink));}
.serif{font-family:Fraunces,serif;font-weight:700;letter-spacing:-.01em;line-height:1.02}
.eyebrow{font-weight:700;letter-spacing:.22em;text-transform:uppercase;color:var(--gold)}
.sub{color:var(--soft);font-weight:500;line-height:1.35}
.icon{border-radius:22.5%;box-shadow:0 18px 40px rgba(0,0,0,.35)}
.cta{display:inline-flex;align-items:center;gap:.5em;background:var(--orange);color:#fff;font-weight:700;border-radius:999px;white-space:nowrap}
.cta2{color:var(--soft);font-weight:500}
.phone{position:absolute;background:#0B0E14;border-radius:13%/6%;padding:2.6%;box-shadow:0 40px 80px rgba(0,0,0,.5);
  outline:2px solid #3A4150;outline-offset:-6px}
.phone img{display:block;width:100%;border-radius:11%/5.2%}
svg.flag{position:absolute;overflow:visible}
"""


def flag_svg(width, height, amp=0.07, waves=1.15, pennant=True, phase=-0.25, mast=True, mast_len=2.6):
    """Wapperende driekleur met plooien (+ wimpel en mast) als inline SVG."""
    n = 120
    ph = height * 0.13 if pennant else 0
    gap = height * 0.07 if pennant else 0
    top0 = ph + gap
    fh = height - top0
    a = fh * amp

    def dy(t):
        return math.sin((t * waves * 2 + phase) * math.pi) * a * (0.3 + t)

    def band(y0, y1, scale=1.0, length=1.0, taper=False):
        pts_t, pts_b = [], []
        for i in range(n + 1):
            t = i / n
            x = width * length * t
            if taper:
                half = (y1 - y0) / 2 * (1 - t * 0.94)
                mid = (y0 + y1) / 2
                pts_t.append((x, mid - half + dy(t) * scale))
                pts_b.append((x, mid + half + dy(t) * scale))
            else:
                pts_t.append((x, y0 + dy(t) * scale))
                pts_b.append((x, y1 + dy(t) * scale))
        pts = pts_t + pts_b[::-1]
        return "M" + " L".join(f"{x:.1f},{y:.1f}" for x, y in pts) + " Z"

    parts = []
    if pennant:
        parts.append(f'<path d="{band(0, ph, 0.8, 1.05, True)}" fill="#FF6600"/>')
    cols = ["#AE1C28", "#FFFFFF", "#21468B"]
    for i, c in enumerate(cols):
        y0 = top0 + fh * i / 3
        y1 = top0 + fh * (i + 1) / 3 + (0.8 if i < 2 else 0)
        parts.append(f'<path d="{band(y0, y1)}" fill="{c}"/>')
    # plooien: verticale stroken met schaduw/licht, geclipt op de vlag
    outline = band(top0, top0 + fh)
    stripes = []
    for i in range(n):
        t = (i + 0.5) / n
        s = math.cos((t * waves * 2 + phase) * math.pi)
        x = width * i / n
        col, op = ("#000", -s * 0.22) if s < 0 else ("#fff", s * 0.12)
        stripes.append(f'<rect x="{x:.1f}" y="{-a*2:.1f}" width="{width/n+0.6:.1f}" height="{height+a*4:.1f}" fill="{col}" opacity="{op:.3f}"/>')
    cid = f"c{abs(hash((width, height, phase))) % 10**8}"
    parts.append(f'<clipPath id="{cid}"><path d="{outline}"/></clipPath><g clip-path="url(#{cid})">{"".join(stripes)}</g>')
    if mast:
        mw = max(5, height * 0.04)
        parts.insert(0, f'<rect x="{-mw:.1f}" y="{-height*0.12:.1f}" width="{mw:.1f}" height="{height*mast_len:.1f}" rx="{mw/2:.1f}" fill="#E8ECF3"/>'
                        f'<circle cx="{-mw/2:.1f}" cy="{-height*0.12:.1f}" r="{mw*1.25:.1f}" fill="#FFBD14"/>')
    return f'<svg class="flag" width="{width:.0f}" height="{height:.0f}" viewBox="0 0 {width:.0f} {height:.0f}">{"".join(parts)}</svg>'


def phone(shot, left, top, width, rotate=0):
    return (f'<div class="phone" style="left:{left}px;top:{top}px;width:{width}px;transform:rotate({rotate}deg)">'
            f'<img src="{SHOT[shot]}"></div>')


def page(w, h, body, extra_css=""):
    return f"<!doctype html><html><head><meta charset='utf-8'><style>{BASE_CSS}{extra_css}</style></head><body style='width:{w}px;height:{h}px'>{body}</body></html>"


BANNERS = {}

# 1) Instagram/Facebook post 1:1 — tekst links, telefoon rechts
BANNERS["instagram-post-1080x1080"] = (1080, 1080, page(1080, 1080, f"""
<div style="position:absolute;left:72px;top:84px;width:520px">
  <img class="icon" src="{ICON}" style="width:120px">
  <div class="eyebrow" style="font-size:22px;margin-top:40px">Vlagdagen</div>
  <div class="serif" style="font-size:78px;margin-top:16px">Mag de vlag vandaag uit?</div>
  <div class="sub" style="font-size:28px;margin-top:26px">Alle Nederlandse vlagdagen, met een seintje op elke vlagdag.</div>
  <div style="margin-top:44px"><span class="cta" style="font-size:30px;padding:18px 34px">vlagdagen.nl</span></div>
  <div class="cta2" style="font-size:22px;margin-top:20px">Ook als app in de App Store</div>
</div>
<div style="position:absolute;left:640px;top:96px">{flag_svg(300, 200)}</div>
{phone('01-vandaag-ja', 640, 360, 360, -4)}
"""))

# 2) Instagram/Facebook post 1:1 — typografisch "Ja. / Nee."
BANNERS["instagram-post-ja-nee-1080x1080"] = (1080, 1080, page(1080, 1080, f"""
<div style="position:absolute;left:0;right:0;top:110px;text-align:center">
  <div class="serif" style="font-size:52px;color:#fff">Mag de vlag vandaag uit?</div>
  <div class="serif" style="font-size:250px;color:var(--gold);margin-top:40px;line-height:1">Ja<span style="color:#AE1C28">.</span></div>
  <div class="serif" style="font-size:120px;color:rgba(255,255,255,.22);margin-top:-6px">of nee<span style="color:rgba(174,28,40,.5)">.</span></div>
  <div class="sub" style="font-size:30px;margin-top:40px">De app en de site zeggen het je meteen,<br>met de wimpel en halfstok volgens het protocol.</div>
  <div style="margin-top:46px;display:flex;gap:22px;justify-content:center;align-items:center">
    <img class="icon" src="{ICON}" style="width:84px">
    <span class="cta" style="font-size:30px;padding:18px 34px">vlagdagen.nl</span>
  </div>
</div>
"""))

# 3) Instagram/Facebook post 4:5
BANNERS["instagram-post-1080x1350"] = (1080, 1350, page(1080, 1350, f"""
<div style="position:absolute;left:72px;right:72px;top:80px;text-align:center">
  <div class="eyebrow" style="font-size:22px">Vlagdagen</div>
  <div class="serif" style="font-size:84px;margin-top:18px">Mag de vlag<br>vandaag uit?</div>
  <div class="sub" style="font-size:30px;margin-top:24px">Aftelklok, ochtendmelding en alle vlagdagen in je agenda.</div>
</div>
<div style="position:absolute;left:110px;top:520px">{flag_svg(330, 220, mast_len=1.9)}</div>
{phone('02-aftellen', 470, 470, 470, 3)}
<div style="position:absolute;left:72px;top:1040px;width:400px">
  <img class="icon" src="{ICON}" style="width:96px">
  <div style="margin-top:28px"><span class="cta" style="font-size:30px;padding:18px 34px">vlagdagen.nl</span></div>
  <div class="cta2" style="font-size:22px;margin-top:18px">Ook als app in de App Store</div>
</div>
"""))

# 4) Story / Reels 1080x1920 — veilige zone 250px boven en onder
BANNERS["story-1080x1920"] = (1080, 1920, page(1080, 1920, f"""
<div style="position:absolute;left:80px;right:80px;top:290px;text-align:center">
  <img class="icon" src="{ICON}" style="width:132px">
  <div class="serif" style="font-size:96px;margin-top:40px">Mag de vlag<br>vandaag uit?</div>
  <div class="sub" style="font-size:34px;margin-top:28px">Ja of nee, in één oogopslag.<br>Met een seintje op elke vlagdag.</div>
</div>
<div style="position:absolute;left:110px;top:920px">{flag_svg(290, 195, mast_len=1.75)}</div>
{phone('01-vandaag-ja', 520, 860, 370, 4)}
<div style="position:absolute;left:150px;top:1300px;width:360px">
  <span class="cta" style="font-size:36px;padding:22px 40px">vlagdagen.nl</span>
  <div class="cta2" style="font-size:26px;margin-top:22px;line-height:1.4">Ook als app<br>in de App Store</div>
</div>
""", "body{background:radial-gradient(ellipse at 80% 40%,rgba(52,99,174,.5),transparent 55%),linear-gradient(180deg,#1D3863,#0F1829 75%)}"))

# 5) Facebook-cover 1640x624 — belangrijke inhoud gecentreerd
BANNERS["facebook-cover-1640x624"] = (1640, 624, page(1640, 624, f"""
<div style="position:absolute;left:80px;top:200px">{flag_svg(250, 168)}</div>
<div style="position:absolute;left:0;right:0;top:0;bottom:0;display:flex;align-items:center;justify-content:center">
  <div style="display:flex;align-items:center;gap:40px;max-width:900px">
    <img class="icon" src="{ICON}" style="width:150px">
    <div>
      <div class="serif" style="font-size:58px;white-space:nowrap">Mag de vlag vandaag uit?</div>
      <div class="sub" style="font-size:26px;margin-top:14px;white-space:nowrap">Alle vlagdagen · <b style="color:#fff">vlagdagen.nl</b> en de iPhone-app</div>
    </div>
  </div>
</div>
{phone('04-agenda', 1360, 130, 220, -5)}
"""))

# 6) LinkedIn-cover 1584x396 — profielfoto zit linksonder, inhoud rechts
BANNERS["linkedin-cover-1584x396"] = (1584, 396, page(1584, 396, f"""
<div style="position:absolute;left:470px;top:110px">{flag_svg(210, 140, pennant=False)}</div>
<div style="position:absolute;right:90px;top:0;bottom:0;display:flex;align-items:center;gap:30px">
  <img class="icon" src="{ICON}" style="width:112px">
  <div>
    <div class="serif" style="font-size:54px">Mag de vlag vandaag uit?</div>
    <div class="sub" style="font-size:22px;margin-top:10px">Alle Nederlandse vlagdagen · <b style="color:#fff">vlagdagen.nl</b> en de iPhone-app</div>
  </div>
</div>
"""))

# 7) Open Graph 1200x630 (delen van vlagdagen.nl)
BANNERS["open-graph-1200x630"] = (1200, 630, page(1200, 630, f"""
<div style="position:absolute;left:72px;top:0;bottom:0;width:640px;display:flex;flex-direction:column;justify-content:center">
  <div style="display:flex;align-items:center;gap:20px">
    <img class="icon" src="{ICON}" style="width:84px">
    <div class="eyebrow" style="font-size:20px">vlagdagen.nl</div>
  </div>
  <div class="serif" style="font-size:72px;margin-top:30px">Mag de vlag vandaag uit?</div>
  <div class="sub" style="font-size:26px;margin-top:20px">Alle Nederlandse vlagdagen volgens de vlaginstructie, met wimpel en halfstok.</div>
</div>
<div style="position:absolute;left:800px;top:70px">{flag_svg(300, 200)}</div>
{phone('01-vandaag-ja', 860, 300, 260, -4)}
"""))


def main():
    with sync_playwright() as p:
        browser = p.chromium.launch()
        for name, (w, h, html) in BANNERS.items():
            page_ = browser.new_page(viewport={"width": w, "height": h}, device_scale_factor=1)
            page_.set_content(html, wait_until="load")
            page_.evaluate("document.fonts.ready")
            out = OUT / f"{name}.png"
            page_.screenshot(path=str(out), full_page=False)
            page_.close()
            print(f"{w}x{h}  {out.name}")
        browser.close()


if __name__ == "__main__":
    main()
