# Fedora Core build failure notes

## Fedora 45 KDE background dependency resolution

The 2026-12-17 Core build log (workflow run 50095415986) shows Anaconda failing its mandatory Software Selection spoke. DNF reports that the following dependency chain cannot be satisfied because Fedora 45 background packages are filtered out:

- `sddm` -> `desktop-backgrounds-compat` -> `f45-backgrounds-base`
- `plasma-workspace` -> `kde-settings-plasma` -> `system-backgrounds-kde` -> `desktop-backgrounds-kde` -> `f45-backgrounds-kde`

The Kickstart package profile previously excluded the Plasma wallpaper compatibility package while also relying on the SDDM/Plasma package set. This fix branch explicitly retains the Fedora background compatibility packages and the dependency providers, and adds regression assertions so a future package-profile edit cannot silently remove them.

## Scope

This change is limited to Fedora Core package resolution. It does not change:
- the Fedora base release or official repositories;
- the Redro wallpaper artwork or default wallpaper;
- SELinux, firewalld, user creation, or installer behavior;
- the Fedora Core size target, which is enforced separately by the build and validation scripts.

## Validation status

- Source inspection: complete.
- Regression assertions: added to `build/core/tests/test-package-profile.sh`.
- Local test execution: not performed in this environment.
- Fedora ISO rebuild: not performed by this branch yet.
- QEMU live boot and installation tests: not performed.

Do not treat this change as verified until the package-profile test passes and a fresh Fedora 45 build confirms that Anaconda Software Selection completes.
