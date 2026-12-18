# Redro OS Image Assets

This directory contains the project-approved Redro artwork used by the Fedora KDE Core edition.

## Current inventory

| File | Purpose |
|---|---|
| `logo for start.png` | Redro application launcher and system branding |
| `wallpaper 1.png` | Default Redro desktop wallpaper |
| `wallpaper 2.png` | Alternative Redro desktop wallpaper |
| `wallpaper 3.png` | Alternative Redro desktop wallpaper |

## Asset handling

- Preserve original files and filenames; do not overwrite or recompress originals.
- The Core Kickstart copies all three wallpapers to `/usr/share/backgrounds/redro/`.
- The logo is used for the launcher identity and the Plymouth spinner watermark.
- Review every new upload visually before packaging it.
- Confirm source and redistribution rights before including new artwork.
- Create optimized derivatives only when needed, keeping the originals.
- Do not fetch unrelated wallpapers or invent replacement artwork.
- Follow `docs/WALLPAPER_POLICY.md`: no cities, landmarks, skylines, maps, governorates, or geographical references.

New approved images should be added to this directory and included in the source-asset regression checks before the final ISO build.
