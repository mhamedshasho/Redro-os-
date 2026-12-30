#!/usr/bin/env python3
"""Static checks for the REDRO Setup browser prototype."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[2]
HTML = ROOT / "installer/prototype/index.html"
CSS = ROOT / "installer/prototype/styles.css"
JS = ROOT / "installer/prototype/app.js"

errors = []
for path in (HTML, CSS, JS):
    if not path.is_file():
        errors.append(f"Missing required file: {path.relative_to(ROOT)}")

if not errors:
    html = HTML.read_text(encoding="utf-8")
    css = CSS.read_text(encoding="utf-8")
    js = JS.read_text(encoding="utf-8")

    for asset in re.findall(r'(?:src|href)="([^"]+)"', html):
        if asset.startswith(("http://", "https://", "#", "mailto:")):
            continue
        target = (HTML.parent / asset).resolve()
        if not target.is_file():
            errors.append(f"HTML asset does not exist: {asset}")

    for required in ("lang=", "viewport", 'id="screen"', 'id="next"', 'id="back"'):
        if required not in html:
            errors.append(f"HTML missing required marker: {required}")

    for required in ("@media", ":focus", "prefers-reduced-motion"):
        if required not in css:
            errors.append(f"CSS missing responsive/accessibility rule: {required}")

    for required in ("addEventListener", "steps =", "No storage device can be modified"):
        if required not in js:
            errors.append(f"JavaScript missing expected behavior marker: {required}")

if errors:
    print("REDRO Setup checks failed:")
    for error in errors:
        print(f" - {error}")
    sys.exit(1)

print("REDRO Setup static checks passed.")
