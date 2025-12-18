#!/usr/bin/env python3
"""Flatten a PNG (remove alpha) by compositing onto a solid background.
Usage: python tools/flatten_icon.py input.png output.png [#RRGGBB]
Default background is white (#FFFFFF).
"""
from __future__ import annotations
import sys
from pathlib import Path
try:
    from PIL import Image
except ImportError:
    print("Pillow not installed. Install with: pip install Pillow", file=sys.stderr)
    sys.exit(2)

if len(sys.argv) < 3:
    print(__doc__, file=sys.stderr)
    sys.exit(1)

inp = Path(sys.argv[1])
out = Path(sys.argv[2])
color = sys.argv[3] if len(sys.argv) > 3 else '#FFFFFF'

if not inp.exists():
    print(f"Input file not found: {inp}", file=sys.stderr)
    sys.exit(1)

im = Image.open(inp)
if im.mode in ("RGBA", "LA") or (im.mode == "P" and 'transparency' in im.info):
    base = Image.new("RGBA", im.size, color)
    base.paste(im, mask=im.split()[-1] if im.mode == 'RGBA' else None)
    # Convert to RGB to drop alpha
    flattened = base.convert("RGB")
else:
    flattened = im.convert("RGB")

flattened.save(out, format="PNG")
print(f"Flattened icon saved to {out}")
