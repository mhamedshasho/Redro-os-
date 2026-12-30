# REDRO Setup implementation

This directory contains the user-facing setup experience and its implementation notes.

## Current components

- `prototype/` — browser-based interaction prototype for the Windows-inspired setup journey.
- `tests/check-prototype.py` — static checks for the prototype's assets, structure, and accessibility markers.
- `../build/core/desktop/redro-installer.sh` — legacy launcher path corrected to start Calamares when present. It is not yet installed by the incomplete Archiso profile.

## Architecture boundary

The browser prototype is a design and interaction reference only. It must never be treated as a disk installer, run privileged commands, or be embedded as a fake installation frontend.

The production live session is planned to use the native Calamares application. Calamares owns privileged installation operations, partitioning, bootloader setup, and filesystem transactions. REDRO owns branding, supported module configuration, slideshow content, desktop launcher, and tested defaults.

## Required integration work

1. Synchronize the complete Archiso profile from the build VM.
2. Confirm the exact Calamares package version and repository source; preserve signature verification.
3. Add the native Calamares configuration and branding files under the Archiso profile's `airootfs/` using the package's actual configuration paths.
4. Add the REDRO installer launcher to the live KDE desktop and application menu.
5. Confirm the launcher starts Calamares through the intended desktop session and privilege mechanism.
6. Verify module order and configuration for locale, keyboard, partitioning, users, bootloader, and summary.
7. Ensure the live account and temporary privileges are not copied into the installed system.
8. Test the entire flow against disposable virtual disks in BIOS and UEFI VMs where supported.
9. Retain logs and evidence for destructive-operation confirmation, cancellation, failure recovery, and first boot.

## Release gate

Do not mark REDRO Setup as implemented until the native installer is configured in the live image and a disposable-disk installation test passes. The browser prototype passing CI is not evidence that the operating-system installer works.
