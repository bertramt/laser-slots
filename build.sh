#!/usr/bin/env bash
# Render every laser-cut part to svgoutputs/ and pngoutputs/.
# Render every root assembly to renders/.
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"
cd "$root"

if ! command -v openscad >/dev/null; then
    echo "openscad is required" >&2
    exit 1
fi

mkdir -p svgoutputs pngoutputs renders

shopt -s nullglob
parts=(parts/part_*.scad)
if ((${#parts[@]} == 0)); then
    echo "no parts/part_*.scad files found" >&2
    exit 1
fi

for scad in "${parts[@]}"; do
    base="$(basename "$scad" .scad)"
    name="${base#part_}"
    title="$(python3 -c 'import sys; print(sys.argv[1].replace("_", " ").capitalize())' "$name")"
    svg="svgoutputs/${name}.svg"
    png="pngoutputs/${name}.png"

    echo "rendering ${name}"
    openscad -q -o "$svg" "$scad"
    python3 - "$svg" "$title" <<'PY'
import pathlib
import re
import sys

path = pathlib.Path(sys.argv[1])
title = sys.argv[2]
text = path.read_text()
text = re.sub(r'(width|height)="([^"]+)mm"', r'\1="\2in"', text)
text = text.replace("<title>OpenSCAD Model</title>", f"<title>{title}</title>")
text = text.replace('fill="lightgray"', 'fill="none"')
text = text.replace('stroke-width="0.5"', 'stroke-width="0.008"')
path.write_text(text)
PY

    openscad -q -o "$png" \
        --imgsize=1200,900 \
        --projection=o \
        --viewall \
        --autocenter \
        --camera=0,0,50,0,0,0 \
        "$scad"
done

echo "wrote ${#parts[@]} svg files to svgoutputs/"
echo "wrote ${#parts[@]} png files to pngoutputs/"

assemblies=(*.scad)
if ((${#assemblies[@]} == 0)); then
    echo "no root .scad files found" >&2
    exit 1
fi

for scad in "${assemblies[@]}"; do
    name="$(basename "$scad" .scad)"
    png="renders/${name}.png"

    echo "rendering ${name}"
    openscad -q -o "$png" \
        --imgsize=1600,1200 \
        --preview \
        --viewall \
        --autocenter \
        --projection=p \
        "$scad"
done

echo "wrote ${#assemblies[@]} png files to renders/"
