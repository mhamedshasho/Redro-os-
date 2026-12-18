# Project Status

**Snapshot date:** 2026-12-15  
**Engineering baseline reviewed:** `work/core-iso-build` at `b65be7621aaf6b9f4c7615cdb50b91a950a3c727`

This document separates implemented work from plans and unverified behavior. Re-check GitHub branches, pull requests, and Actions before relying on status snapshots.

## Current implementation

### Redro OS Core

| Area | Repository state |
|---|---|
| Base | Fedora Linux 45 |
| Desktop | KDE Plasma |
| Kickstart | `build/core/redro-core.ks` |
| Build script | `build/core/build-iso.sh` |
| CI workflow | `.github/workflows/build-core-iso.yml` |
| Display manager | SDDM |
| Installer packages | Anaconda graphical and text packages |
| Networking | NetworkManager and Wi-Fi |
| Security defaults | SELinux enforcing; Firewalld enabled |
| Branding | Logo and three image assets under `assets/images/` |
| Live user | `redro` with automatic sign-in and passwordless sudo for the experimental live session |
| Installed-system onboarding | Not yet proven; requires separate testing |

Source configuration does not prove that an ISO is bootable, installable, secure for permanent use, or compatible with all hardware.

### Core Light

Debian + XFCE is a planned edition, not a verified build in the reviewed baseline. The baseline contains no Core Light build script, installer profile, CI workflow, or package manifest. Treat it as planned until these deliverables exist and are tested.

## Build and pull-request snapshot

[GitHub Actions run #30](https://github.com/mhamedshasho/Redro-os-/actions/runs/49527365103):

- Source commit: `b65be7621aaf6b9f4c7615cdb50b91a950a3c727`.
- Final status: `completed`; conclusion: `failure`.
- The Fedora live-image build step failed. No ISO artifact was produced.
- Diagnostics artifact: [redro-os-core-diagnostics-30](https://github.com/mhamedshasho/Redro-os-/actions/runs/49527365103/artifacts/16875365661).
- The complete job log shows the image installation completed and Lorax entered `Building boot.iso`, then `running x86.tmpl`. The build script subsequently exited with code `20`.
- In `build/core/build-iso.sh`, exit code `20` is explicitly emitted when the result directory contains no `.iso` file after `livemedia-creator` returns. This confirms the immediate failure condition: the expected ISO was absent. It does **not** identify why Lorax did not leave an ISO in the result directory.
- The captured log has no definitive Lorax exception before the script's no-ISO check. Do not claim a specific underlying cause without deeper Lorax/xorriso diagnostics.
- The earlier missing `EFI/BOOT` directory failure was from a different build attempt; do not assume it explains run #30.

Open draft pull requests at snapshot time:

- [PR #1 — Build diagnostics and timeout](https://github.com/mhamedshasho/Redro-os-/pull/1)
- [PR #2 — ISO size limit and UEFI verification](https://github.com/mhamedshasho/Redro-os-/pull/2)
- [PR #3 — AI and developer onboarding](https://github.com/mhamedshasho/Redro-os-/pull/3)

Inspect their current state and diffs before relying on or merging their changes.

## Immediate engineering task

Investigate why `livemedia-creator` reaches `Building boot.iso` but the script finds no ISO in `/results/iso-output`. Capture the full Lorax/xorriso command output, relevant temporary work-directory contents before cleanup, and the actual subprocess exit status. Preserve the failing workspace or a focused diagnostic bundle on failure. Do not treat exit code 20 as the root cause; it is the build script's downstream "no ISO found" guard.

## Release blockers

1. Produce an ISO from a known commit and preserve complete build logs.
2. Identify and fix the underlying no-ISO failure from run #30.
3. Verify ISO structure, boot files, exact byte size, and SHA-256.
4. Boot in a disposable VM using UEFI; test legacy BIOS if supported.
5. Verify KDE, display, networking, audio, and included applications.
6. Run Anaconda against a disposable virtual disk and inspect its storage decisions.
7. Verify permanent-user creation, password policy, sudo privileges, and that live-session autologin/passwordless sudo do not leak into the installed system.
8. Boot the installed system, reboot again, and apply normal Fedora updates.
9. Record VM configuration, results, limitations, and known issues.
10. Review included software and artwork licensing before distribution.

## Roadmap

### Priority 0 — Reliable Core build
- Produce actionable diagnostics and reliable failure codes.
- Verify required UEFI boot content.
- Keep successful ISO artifacts separate from diagnostic artifacts.
- Record package inventory, build metadata, byte size, and SHA-256.
- Resolve size-target discrepancies between documentation, build script, and open PRs.

### Priority 1 — Safe installation
- Test Anaconda storage behavior in a disposable VM.
- Separate live-session convenience from installed-system account policy.
- Define safe permanent-user onboarding.
- Document tested firmware and storage configurations.

### Priority 2 — User experience
- Review branding, wallpapers, localization, accessibility, and welcome flow.
- Test Discover and system updates.
- Document hardware limitations honestly.

### Priority 3 — Core Light
- Define a Debian stable release and XFCE package profile.
- Add an independent reproducible build process and CI workflow.
- Reuse shared Redro artwork without mixing package repositories.
- Test installation and first boot independently.

## Maintaining this file

Update the snapshot date, baseline commit, current build run, pull-request state, and blockers when engineering status changes. Keep facts separate from assumptions and plans.
