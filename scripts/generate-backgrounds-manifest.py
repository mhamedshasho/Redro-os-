#!/usr/bin/env python3
"""Build a static gallery manifest from Redro wallpaper images."""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
GALLERY = ROOT / "docs" / "backgrounds"
FALLBACKS = ROOT / "docs" / "assets" / "images"
EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp", ".avif"}
files = [p for p in GALLERY.rglob("*") if p.is_file() and p.suffix.lower() in EXTENSIONS] if GALLERY.exists() else []
if not files:
    files = [p for p in FALLBACKS.glob("wallpaper-*") if p.is_file() and p.suffix.lower() in EXTENSIONS]
def category(name):
    value = name.lower()
    return "light" if "light" in value else "core" if "core" in value else "official"
items = []
for path in sorted(files):
    items.append({"title": path.stem.replace("-", " ").replace("_", " ").title(), "filename": path.name, "src": path.relative_to(ROOT / "docs").as_posix(), "category": category(path.stem), "bytes": path.stat().st_size, "format": path.suffix.lstrip(".").upper()})
out = ROOT / "docs" / "backgrounds.json"
out.write_text(json.dumps({"wallpapers": items}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"Generated {out} with {len(items)} wallpaper(s)")
