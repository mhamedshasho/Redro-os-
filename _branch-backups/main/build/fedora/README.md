# Fedora Core build

This directory is the implementation entry point for Redro OS Core (Fedora KDE).

## Build method

Use Fedora's supported Lorax `livemedia-creator` tooling with a reviewed Kickstart profile. Run the build in a clean Fedora environment matching the selected Fedora release. Do not build from an arbitrary host distribution.

## Required inputs

- A pinned Fedora release and matching official repositories.
- A Kickstart profile defining the KDE desktop, installer/live environment, locale defaults, and required hardware support.
- Reviewed Redro artwork from `assets/images/`.
- A package manifest generated from the actual build environment.

## Release checks

A candidate is not publishable until all of the following are recorded:

- Successful clean build and exact ISO byte size.
- SHA-256 checksum and package inventory.
- UEFI boot test and legacy BIOS test where supported.
- Live-session startup and installer completion in a VM.
- Network, storage, audio, display, graphical updates, and reboot checks.
- Wallpaper/logo review against `docs/WALLPAPER_POLICY.md`.

## Important

No Kickstart profile or verified ISO is claimed by this planning file. The profile must be added and tested before a build can be called reproducible. Keep the Core Light Debian build independent from this Fedora workflow.
