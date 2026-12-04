#!/usr/bin/env python3
"""Hueman Bar identity: palette ramps, contrast table, favicons, HTML page."""
from __future__ import annotations

import colorsys
import json
import pathlib
import shutil
import subprocess

HERE = pathlib.Path(__file__).resolve().parent
MARK = HERE / "logo" / "hueman-mark.svg"

DESERT = "#F87060"  # locked warm
NIGHT = "#102542"   # locked cool
WARM_WHITE = "#FBF7F1"


def rgb(h: str):
    h = h.lstrip("#")
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


def hexs(c):
    return "#%02X%02X%02X" % tuple(max(0, min(255, round(v))) for v in c)


def mix(a, b, t):
    a, b = rgb(a), rgb(b)
    return hexs(tuple(a[i] + (b[i] - a[i]) * t for i in range(3)))


def scale(a, k):
    return hexs(tuple(v * k for v in rgb(a)))


def lum(h):
    def ch(v):
        v /= 255
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4

    r, g, b = (ch(v) for v in rgb(h))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(a, b):
    la, lb = lum(a), lum(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


def search_lightness(hue_hex, against, floor, direction):
    r, g, b = (v / 255 for v in rgb(hue_hex))
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    for i in range(0, 200):
        ll = min(1, max(0, l + direction * i * 0.005))
        c = hexs(tuple(v * 255 for v in colorsys.hls_to_rgb(h, ll, s)))
        if all(contrast(c, g2) >= floor for g2 in against):
            return c
    raise SystemExit(f"no lightness meets floor for {hue_hex}")


P = {}
P["desert"] = DESERT
P["night"] = NIGHT
P["paper-1"] = mix(DESERT, WARM_WHITE, 0.82)
P["paper-2"] = mix(DESERT, WARM_WHITE, 0.90)
P["paper-3"] = mix(DESERT, WARM_WHITE, 0.95)
P["desert-deep"] = mix(DESERT, NIGHT, 0.18)
P["desert-line"] = mix(DESERT, NIGHT, 0.35)
P["ink-0"] = scale(NIGHT, 0.72)
P["ink-1"] = NIGHT
P["ink-3"] = mix(NIGHT, DESERT, 0.12)
P["ink-line"] = mix(NIGHT, DESERT, 0.28)

paper_grounds = [P["paper-1"], P["paper-2"], P["paper-3"], P["desert-deep"]]
ink_grounds = [P["ink-0"], P["ink-1"], P["ink-3"]]

P["text-on-paper"] = search_lightness(NIGHT, [P["paper-2"]], 4.5, -1)
P["text-on-ink"] = search_lightness(DESERT, [P["ink-1"]], 4.5, 1)
P["muted-on-paper"] = search_lightness(NIGHT, [P["paper-2"]], 4.5, 1)
# ensure muted still passes
if contrast(P["muted-on-paper"], P["paper-2"]) < 4.5:
    P["muted-on-paper"] = P["text-on-paper"]
P["muted-on-ink"] = search_lightness(DESERT, [P["ink-1"]], 4.5, -1)
P["accent"] = DESERT
P["accent-on-paper"] = search_lightness(DESERT, [P["paper-2"]], 4.5, -1)
P["on-accent"] = search_lightness(NIGHT, [DESERT], 4.5, -1)

roles = {
    "desert": "Locked warm. Active phase on the day arc; accent fills.",
    "night": "Locked cool. Night ground and structure.",
    "paper-1": "Warm paper surface (cards).",
    "paper-2": "Primary light reading ground.",
    "paper-3": "Lightest tint; selected rows.",
    "desert-deep": "Warm wells / pressed on paper.",
    "desert-line": "Hairlines on paper. Not for text.",
    "ink-0": "Deepest night panel.",
    "ink-1": "Primary night ground.",
    "ink-3": "Raised night surface.",
    "ink-line": "Hairlines on night. Not for text.",
    "text-on-paper": "Body text on paper.",
    "text-on-ink": "Body / accent-readable text on night.",
    "muted-on-paper": "Captions on paper.",
    "muted-on-ink": "Captions on night.",
    "accent": "Active phase marker (same as desert).",
    "accent-on-paper": "Accent text/links on paper (≥4.5:1).",
    "on-accent": "Text on desert fill.",
}

pairs = [
    ("text-on-paper", "paper-2", "Body on paper", "text", 4.5),
    ("text-on-paper", "paper-1", "Body on card", "text", 4.5),
    ("text-on-paper", "paper-3", "Body on light tint", "text", 4.5),
    ("muted-on-paper", "paper-2", "Caption on paper", "text", 4.5),
    ("accent-on-paper", "paper-2", "Accent text on paper", "text", 4.5),
    ("on-accent", "desert", "Label on accent fill", "text", 4.5),
    ("text-on-ink", "ink-1", "Body on night", "text", 4.5),
    ("text-on-ink", "ink-0", "Body on deep night", "text", 4.5),
    ("muted-on-ink", "ink-1", "Caption on night", "text", 4.5),
    ("paper-2", "ink-1", "Paper text on night ground", "text", 4.5),
    ("desert", "ink-1", "Mark on night", "ui", 3.0),
    ("night", "paper-2", "Mark on paper", "ui", 3.0),
]

contrast_rows = []
for fg, bg, use, kind, floor in pairs:
    ratio = round(contrast(P[fg], P[bg]), 2)
    contrast_rows.append(
        {
            "fg": fg,
            "fg_hex": P[fg],
            "bg": bg,
            "bg_hex": P[bg],
            "use": use,
            "kind": kind,
            "ratio": ratio,
            "floor": floor,
            "pass": ratio >= floor,
        }
    )

failed = [r for r in contrast_rows if r["kind"] == "text" and not r["pass"]]
if failed:
    raise SystemExit("contrast failures: " + json.dumps(failed, indent=2))

palette = {
    "locked": {"desert": DESERT, "night": NIGHT},
    "tokens": P,
    "roles": roles,
    "contrast": contrast_rows,
}
(HERE / "palette.json").write_text(json.dumps(palette, indent=2) + "\n")

css = [":root {"]
for k, v in P.items():
    css.append(f"  --hueman-{k}: {v};")
css.append("}")
(HERE / "tokens.css").write_text("\n".join(css) + "\n")

md = ["# Contrast", "", "| Pair | Ratio | Floor | Pass |", "|---|---:|---:|---|"]
for r in contrast_rows:
    md.append(f"| {r['fg']} on {r['bg']} ({r['use']}) | {r['ratio']} | {r['floor']} | {r['pass']} |")
(HERE / "CONTRAST.md").write_text("\n".join(md) + "\n")

# favicons via rsvg-convert if present
favicon = HERE / "favicon"
favicon.mkdir(exist_ok=True)
if shutil.which("rsvg-convert") and MARK.exists():
    for size in (32, 128, 256, 1024):
        out = favicon / f"icon-{size}.png"
        subprocess.run(
            ["rsvg-convert", "-w", str(size), "-h", str(size), str(MARK), "-o", str(out)],
            check=False,
        )

swatches = "".join(
    f'<div class="swatch"><div class="chip" style="background:{v}"></div><code>{k}<br>{v}</code></div>'
    for k, v in P.items()
)
rows = "".join(
    f"<tr><td>{r['use']}</td><td><code>{r['fg_hex']}</code> on <code>{r['bg_hex']}</code></td>"
    f"<td>{r['ratio']}</td><td>{'PASS' if r['pass'] else 'FAIL'}</td></tr>"
    for r in contrast_rows
)

html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"/>
<title>Hueman Bar — identity</title>
<link rel="stylesheet" href="tokens.css"/>
<style>
  body {{ margin: 0; font-family: "IBM Plex Sans", system-ui, sans-serif; background: var(--hueman-paper-2); color: var(--hueman-text-on-paper); }}
  main {{ max-width: 960px; margin: 0 auto; padding: 48px 24px; }}
  h1 {{ font-weight: 600; letter-spacing: -0.02em; }}
  .hero {{ display: flex; gap: 24px; align-items: center; margin-bottom: 40px; }}
  .hero img {{ width: 128px; height: 128px; border-radius: 28px; }}
  .swatches {{ display: grid; grid-template-columns: repeat(auto-fill, minmax(120px, 1fr)); gap: 12px; }}
  .chip {{ height: 64px; border-radius: 8px; border: 1px solid var(--hueman-desert-line); }}
  .swatch code {{ font-size: 11px; }}
  table {{ width: 100%; border-collapse: collapse; margin-top: 24px; }}
  th, td {{ text-align: left; padding: 8px; border-bottom: 1px solid var(--hueman-desert-line); font-size: 14px; }}
  .night {{ background: var(--hueman-ink-1); color: var(--hueman-text-on-ink); padding: 24px; border-radius: 16px; margin-top: 32px; }}
  .arc {{ height: 8px; border-radius: 99px; background: linear-gradient(90deg, #2A3F55, var(--hueman-desert), #2A3F55); margin: 16px 0; }}
</style>
</head>
<body>
<main>
  <div class="hero">
    <img src="logo/hueman-mark.svg" alt="Hueman Bar mark"/>
    <div>
      <h1>Hueman Bar</h1>
      <p>Puts your day, wind-down, and sleep back into the colour of your screen.</p>
      <div class="arc" aria-hidden="true"></div>
    </div>
  </div>
  <h2>Tokens</h2>
  <div class="swatches">{swatches}</div>
  <h2>Contrast</h2>
  <table><thead><tr><th>Use</th><th>Pair</th><th>Ratio</th><th>Pass</th></tr></thead><tbody>{rows}</tbody></table>
  <div class="night">
    <h2>Night ground</h2>
    <p>Dark Blue structure with Desert Sand for the active phase of the day arc.</p>
  </div>
</main>
</body>
</html>
"""
(HERE / "index.html").write_text(html)
print("wrote palette.json tokens.css CONTRAST.md index.html")
for r in contrast_rows:
    if r["kind"] == "text":
        print(f"  {r['ratio']:5.2f}  {r['use']}")
