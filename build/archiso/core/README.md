# Redro OS Core — Archiso Source Snapshot

Active target: Arch Linux + KDE Plasma + Archiso (x86_64).

## Source provenance

`packages.x86_64` is the 142-name package manifest captured from the owner's uploaded build-VM inventory. The full installed package snapshot (727 entries), explicitly installed package snapshot (34 entries), and KDE package subset (53 entries) are stored under `reports/`.

This is a partial source synchronization, not yet a complete Archiso profile. The exact `profiledef.sh`, `pacman.conf`, `airootfs/`, and boot profile directories still need to be copied from `~/RedroOS-Profile`. Do not run mkarchiso against this folder yet.

## Release identity

Use `scripts/generate-release-metadata.sh ROOTFS VERSION CHANNEL COMMIT` to generate `ROOTFS/etc/redro-release`. The version and commit must come from the actual release tag/source commit. Do not guess a release number.

## Updates

The initial Redro Update Center fallback is `desktop/redro-update-center.sh`. It reads the installed `/etc/redro-release` identity and opens Konsole to run a full `sudo pacman -Syu` transaction against the configured Arch repositories. Install it as `/usr/lib/redro/redro-update-center` with mode `0755`, and install the desktop entry under `/usr/share/applications/`. It is source-tested but is not yet wired into the incomplete Archiso profile.

Redro-specific package updates will use a dedicated signed repository only after its packages, signing key, metadata, and hosting are ready. See [the update policy](../../../docs/UPDATE_POLICY.md).

## Validation

Run:

```bash
bash -n scripts/generate-release-metadata.sh tests/*.sh
bash tests/test-release-metadata.sh
bash tests/test-package-manifest.sh
bash tests/test-update-center.sh
```

These tests validate source files only; they do not build or boot an ISO.

## Profile completion checklist

See [PROFILE_INTEGRATION_CHECKLIST.md](PROFILE_INTEGRATION_CHECKLIST.md) for the required source snapshot, package review, Calamares integration gates, and disposable-VM validation sequence. This checklist does not replace the missing profile files.
