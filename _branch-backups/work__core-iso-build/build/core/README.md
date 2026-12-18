# Redro OS Core ISO build

Redro OS Core is an experimental Fedora Linux 45 desktop profile using KDE Plasma. Fedora provides the kernel, system services, package manager, security framework, and upstream repositories. Redro provides the selected package profile, live-session defaults, product identity, artwork, and image-build configuration.

## Build contents

The Kickstart profile selects KDE Plasma, SDDM, Anaconda, Falkon, Dolphin, Konsole, Kate, Ark, Spectacle, Discover, NetworkManager/Wi-Fi, Firewalld, SELinux, kernel and bootloader packages, recovery tools, English and Arabic locale/font coverage, and Redro artwork. Falkon uses QtWebEngine, which is already present for Discover. Firefox is not preinstalled to reduce the live image, but remains installable from Fedora's official repositories. The profile avoids the broad `@kde-desktop-environment` group. The build extracts `/LiveOS/squashfs.img` from the completed ISO, mounts the direct SquashFS root read-only, and records the target RPM manifest, exact package names, and installed sizes.

## Redro desktop integration

The live desktop installs the three approved Redro wallpapers under
`/usr/share/backgrounds/redro/`. A first-session KDE autostart helper applies
the default Redro wallpaper once, then records a per-user marker so later
wallpaper choices are preserved. The wallpaper selector can browse the same
directory.

The Redro icon theme overlays the launcher icons while inheriting Breeze Dark
for all other icons. The Plymouth spinner watermark is replaced with the
approved Redro logo and the initramfs is rebuilt so the boot splash uses the
same identity.

A native KDE Welcome dialog is shown on first login. It offers an installation
action and a desktop-exploration path. The live desktop also exposes an
`Install Redro OS` application-menu entry and desktop shortcut. The launcher
uses Fedora's installed Anaconda GUI through the live-install path; it does not
replace Anaconda or bypass its storage confirmation flow.

These integrations are source-implemented but must still be confirmed in a
fresh BIOS/UEFI live boot. Do not mark the desktop or installer gate passed
until screenshots and a disposable-disk installation test are recorded.

## Live session security

The experimental live image creates a `redro` user, enables SDDM automatic sign-in, removes the live user's password, and grants passwordless sudo through the wheel group. This is a convenience configuration for a disposable live session only. It is not an acceptable permanent installed-system security model.

Before release, prove in a disposable VM that Anaconda creates a separate permanent user and that the empty live password, automatic sign-in, and passwordless sudo are not copied into the installed system.

## Build workflow

The workflow is `.github/workflows/build-core-iso.yml`. It builds Fedora 45 in a privileged Podman container on a GitHub-hosted Ubuntu runner. The workflow can be run manually or by pushes to its configured branches and paths. Review the current workflow before triggering builds.

The build script writes the ISO and build report under `/results/iso-output`. It stores validation reports, the target RPM inventory, tool versions, and Lorax logs under `/results`. The RPM inventory helper runs before size validation so an oversized candidate still yields package-size evidence.

## Current build status

Run #43, ID `49676586738`, used commit `78a3ef5bccc5d16583761c483e69e6b1678cde22`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49676586738

- The Core image built and passed the strict size, filesystem, kernel/initramfs, BIOS/UEFI catalog, and required UEFI-loader checks. The ISO artifact is [redro-os-core-iso-43](https://github.com/mhamedshasho/Redro-os-/actions/runs/49676586738/artifacts/16943034187); diagnostics are [redro-os-core-diagnostics-43](https://github.com/mhamedshasho/Redro-os-/actions/runs/49676586738/artifacts/16942464934).
- ISO: 1,941,565,440 bytes (1.941565440 decimal GB), SHA-256 `d385b5a7ec94773fc2b8bf165b97725870f62c36d7150b2d2dfac10d3b3d54a2`. It is 58,434,560 bytes below the strict 2,000,000,000-byte ceiling.
- The target runtime contains 1,077 RPMs totaling 3,658,125,247 RPM-reported installed bytes. Exact-name required-package validation passed. SquashFS is 1,653,279,080 bytes, XZ-compressed, with 1,048,576-byte blocks. The ISO listing contains `/images/pxeboot/vmlinuz`, `/images/pxeboot/initrd.img`, `/EFI/BOOT/BOOTX64.EFI`, and `/EFI/BOOT/grubx64.efi`; the boot catalog includes BIOS and UEFI entries.
- Run #43 replaces Firefox with the official Fedora Falkon browser and reuses QtWebEngine already installed for Discover. Falkon measures 14,848,235 RPM-reported installed bytes; Firefox in Run #42 measured 314,968,273 bytes. Firefox remains installable through Fedora and Discover. Arabic system locale, keyboard, and fonts remain.
- The build report explicitly says actual UEFI/BIOS VM boot and installer testing were not performed. The current sandbox is ARM64 without `/dev/kvm` or QEMU; these gates remain open.

## Run #36 Qt package-resolution failure

Run #36, ID `49652014357`, failed during Fedora software selection on commit `cff27aa7e9d08f002ce91a8e33e6ac1298134562`: https://github.com/mhamedshasho/Redro-os-/actions/runs/49652014357. Fedora requires `libQt6WebView.so.6` for `plasma-discover`; the trial excluded `qt6-qtwebview`, so Discover and its notifier could not resolve. The build stopped before ISO creation or target RPM inventory. No size, checksum, or package delta exists for Run #36.

## Run #43 browser substitution result

Replacing Firefox with Falkon produced the first size-compliant Core ISO. The target contains the browser, and QtWebEngine is shared with Discover. Firefox remains installable from Fedora's official repositories. Source: https://packages.fedoraproject.org/pkgs/falkon/falkon/fedora-45.html.

The Run #43 size and structural checks passed in hosted CI. The ISO has not yet been booted in a VM. Disposable UEFI/BIOS boot, desktop checks, Anaconda installation, installed-user security, reboot, and update testing remain open.

## QEMU live-boot smoke test

The manual workflow `.github/workflows/test-core-iso-qemu.yml` is maintained on `main`. It retrieves the Run #43 artifact, verifies its source commit, artifact identity, exact byte size, and SHA-256, then boots the image once with SeaBIOS and once with OVMF on a hosted x86_64 runner. Each guest has a read-only optical ISO, no network interface, and no hard disk. UEFI uses a fresh disposable OVMF variable store. QEMU screenshots and OCR evidence are uploaded even when a test fails.

The smoke-test workflow also runs automatically when its diagnostic script or regression tests change on `work/core-iso-build`. Tesseract uses block-text OCR for TTY diagnostics so shell prompts are not lost by sparse-text segmentation.

The smoke test must require the configured Redro wallpaper's `Redro OS` branding and `Simple`/`Powerful` tagline in the guest framebuffer; bootloader text alone is not a pass. It detects the distinct `Start Redro OS` and `Test this media` rows in either firmware's menu, saves that menu frame, then sends Home and Enter to choose the first live entry. It polls every three seconds during early boot so it does not miss the short menu. Regression tests cover both menu renderers, boot-message false positives, OCR's `0S`/`OS` confusion, and the key sequence. A passing smoke test proves a live graphical boot only. It does not test Anaconda, installed-user security, audio, networking, or physical hardware.

## Installer and storage safety
The Kickstart contains `zerombr`, `clearpart --all --initlabel`, and explicit partition directives for the livemedia-creator build target. These directives are not proof that the generated user-facing Anaconda flow is safe. Test the actual installer only against a newly created disposable VM disk. Inspect the target-disk selection and storage summary. Never test on a real disk or any disk containing important data.

## Validation requirements

- ISO size strictly below 2,000,000,000 bytes.
- Exact byte size and SHA-256 recorded.
- ISO contains kernel, initramfs, and required UEFI boot files.
- UEFI boot tested; legacy BIOS tested if supported.
- KDE desktop, display, input, audio, networking, Wi-Fi, browser, file manager, terminal, settings, and core apps tested.
- Anaconda installation to disposable virtual disk tested.
- Permanent user, password, sudo, SELinux, firewall, reboot, and updates verified.
- No release claim until evidence is recorded.


## Live branding repair CI update — 2026-12-17

The first-run Welcome script was rewritten after the previous source edit left duplicated text outside the conditional. Its exact replacement passed `bash -n` locally. The installer and wallpaper initialization scripts also passed local `bash -n`.

The Fedora package resolver showed that `kde-settings-plasma` depends on `system-backgrounds-kde`, supplied by `desktop-backgrounds-kde`. The profile must not exclude `desktop-backgrounds-kde`; the target RPM inventory validator requires it, while the Kickstart regression test now checks that it is not explicitly excluded rather than requiring it to be listed as a direct install request.

CI sequence:
- Run #74 / ID `50039805910`: failed at shell syntax validation of the malformed Welcome script.
- Run #75 / ID `50094905625`: failed because the package-profile test file had lost its executable bit during a Git tree update.
- Run #76 / ID `50095053396`: the executable bit was restored; the test then correctly caught that the KDE background dependency was not a direct Kickstart package line. This was a test expectation error, not a DNF dependency-resolution failure.
- Run #77 / ID `50095415986`: queued for the corrected regression test. Inspect this run before proceeding.

The branch now preserves mode 100755 on both `build/core/tests/test-package-profile.sh` and `build/core/validate-target-package-requirements.sh`. No new ISO from this repair has passed build, size, checksum, or VM validation yet.


## Current engineering workflow — implementation before ISO build

The owner requires the complete source implementation to be finished before the next ISO build. Do not trigger an ISO build for individual source commits. The Core ISO workflow is therefore manual-only; dispatch it once after desktop integration, installer, package selection, security review, regression tests, and documentation are ready.

The QEMU workflow is also manual-only. It requires the exact successful build run ID, source commit, artifact name, ISO byte size, and SHA-256. The QEMU runner has no baked-in ISO checksum or size, preventing accidental testing of an outdated artifact.

The latest source work adds checks that the approved Redro logo and all three wallpapers exist and are referenced by Kickstart, checks the Redro Plymouth watermark and system identity, and tests that QEMU requires an explicit artifact identity. These are source-level checks; they do not prove the live desktop or installer works.

An earlier build run #77 (ID `50095415986`) had already started before the manual-only workflow policy was committed. It targets an older commit and is not the final consolidated build. Do not dispatch another ISO build until implementation is complete.


## Fedora desktop dependency resolution finding — Run #77

Run #77 / ID `50095415986` failed during Anaconda software selection before image composition. The package solver identified two excluded dependency chains:
- `sddm` requires `desktop-backgrounds-compat`, which requires `f45-backgrounds-base`.
- `plasma-workspace` requires `kde-settings-plasma`, which requires `system-backgrounds-kde`, provided by `desktop-backgrounds-kde`, which requires `f45-backgrounds-kde`.

The Kickstart explicitly excluded both `f45-backgrounds-base` and `f45-backgrounds-kde`, so Anaconda could not resolve the desktop. Those exclusions have been removed. The target package validator now requires both dependency packages, and the package-profile regression test rejects reintroducing either exclusion.

The Redro wallpapers remain installed under `/usr/share/backgrounds/redro/` and are selected as the default. Fedora's background packages remain only because Fedora's SDDM and Plasma packages require them; their presence must not be confused with the default Redro desktop branding. No new ISO build was started for this correction.


## Redro desktop utilities

The application menu now exposes four Redro-branded entry points:
- **Welcome to Redro OS** — first-login orientation with an install-or-explore choice.
- **Install Redro OS** — launches Fedora's supported Anaconda live-install path.
- **Redro Control Center** — opens KDE System Settings, reusing the native settings modules.
- **Redro Update Center** — opens KDE Discover's update mode, which uses Fedora's package/update backend.

These are native KDE desktop entries and small shell launchers, not HTML pages or a replacement desktop shell. The Control Center and Update Center depend on the existing `plasma-systemsettings` and `plasma-discover` packages. Their actual menu visibility and launch behavior still require a fresh live-session test.
