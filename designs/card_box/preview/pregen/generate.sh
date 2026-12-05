#!/bin/sh
# Renders the fixed parts of the card box with desktop OpenSCAD (Manifold: seconds,
# not the minutes openscad-wasm would need) into binary STL files next to this script.
# The per-player pieces (risers, tabbed dividers) are rendered live in the browser.
set -e
cd "$(dirname "$0")"
SCAD=../../box_v2.scad
for part in base_left base_right insert lid_left lid_right clip wall_strip top_strip \
            slider_left slider_right spreader; do
  openscad-nightly --backend=manifold --export-format binstl -D "part=\"$part\"" -o "$part.stl" "$SCAD"
  echo "$part"
done
# the same parts in assembled position, for the page's whole-box view
for part in base insert lid clips strips sliders spreader; do
  openscad-nightly --backend=manifold --export-format binstl -D "part=\"asm_$part\"" -o "asm_$part.stl" "$SCAD"
  echo "asm_$part"
done
ls -la *.stl
