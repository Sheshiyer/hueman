# Hand composites — Hueman mark on campaign stills

Governor S1 identity follow-up: campaign stills from round 3 were generated with **model-drawn arc stand-ins**. These PNGs composite the **final vector mark** (`hueman-mark.svg`) onto clear space using `rsvg-convert` and ImageMagick — no recoloring of the SVG.

## Mark source

| File | Role |
|------|------|
| `brand/04-identity/logo/hueman-mark.svg` | Final day-arc mark (Dark Blue `#102542` tile, Desert Sand `#F87060` active segment) |

Rasterized at native SVG colors only (`rsvg-convert -w/-h`).

## Inputs (round-3 stills)

| File | Description |
|------|-------------|
| `brand/06-generated/round-3/11-og-share-card.png` | OG / share card concept (1536×1024) |
| `brand/06-generated/round-3/12-product-hunt-gallery.png` | Product Hunt gallery sheet (1536×1024); hero crop from frame **01** |

Prompt sidecars: `*.prompt.txt` alongside each still.

## Outputs (this folder)

| File | Derived from | Placement |
|------|--------------|-----------|
| `og-with-mark.png` | `11-og-share-card.png` | Mark 128×128 px, upper-left warm-paper margin (+56,+48) |
| `ph-hero-with-mark.png` | Crop of `12-product-hunt-gallery.png` frame 01 (~668×348) | Mark 96×96 px, upper-right clear space (+36,+28) |

## Commands (reference)

```bash
rsvg-convert -w 128 -h 128 brand/04-identity/logo/hueman-mark.svg -o mark.png
magick brand/06-generated/round-3/11-og-share-card.png \
  \( mark.png \) -gravity NorthWest -geometry +56+48 -composite \
  brand/06-generated/composites/og-with-mark.png
```

## Notes

- **Hand composites** — not regenerated; background arcs in the stills remain model art.
- Palette lock: Desert Sand / Dark Blue only in the mark; do not tint the SVG when compositing.
- Internal concept boards; not shipping artwork.