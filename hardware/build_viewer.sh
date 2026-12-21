#!/bin/bash
# Exports every piece of dock.scad as its own STL for the 3D assembly view (../docs/guide/assemble.html).
# Re-run after changing dock.scad.
set -euo pipefail
cd "$(dirname "$0")"
viewer="../docs/guide/viewer"
mkdir -p "$viewer"
for p in tray foot platter board mini plug cord light felt sensor chip jumpers strip; do
  openscad -q -D "part=\"$p\"" -o "$viewer/$p.stl" dock.scad
done
openscad -q -D 'part="lid_view"' -o "$viewer/lid.stl" dock.scad   # in place, not flipped for printing
echo "exported $(ls "$viewer"/*.stl | wc -l | tr -d ' ') pieces to $viewer/"
