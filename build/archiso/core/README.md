# Redro OS Core — Archiso Source Snapshot

Active target: Arch Linux + KDE Plasma + Archiso (x86_64).

## Source provenance

`packages.x86_64` is the 142-name package manifest captured from the owner's uploaded build-VM inventory. The full installed package snapshot (727 entries), explicitly installed package snapshot (34 entries), and KDE package subset (53 entries) are stored under `reports/`.

This is a partial source synchronization, not yet a complete Archiso profile. The exact `profiledef.sh`, `pacman.conf`, `airootfs/`, and boot profile directories still need to be copied from `~/RedroOS-Profile`. Do not run mkarchiso against this folder yet.

## Release identity

Use `scripts/generate-release-metadata.sh ROOTFS VERSION CHANNEL COMMIT` to generate `ROOTFS/etc/redro-release`. The version and commit must come from the actual release tag/source commit. Do not guess a release number.

## Updates

Installed systems follow official Arch repositories using full system upgrades (`pacman -Syu`). Redro-specific package updates will use a dedicated signed repository only after its packages, signing key, metadata, and hosting are ready. See [the update policy](../../../docs/UPDATE_POLICY.md).

## Validation

Run:

```bash
bash -n scripts/generate-release-metadata.sh tests/*.sh
bash tests/test-release-metadata.sh
bash tests/test-package-manifest.sh
```

These tests validate source files only; they do not build or boot an ISO.
