# Changelog

## Unreleased — Core build direction

- Set Redro OS Core's active target to Arch Linux + KDE Plasma using Archiso.
- Set the running KDE desktop in the build VM as the source-of-truth reference for the ISO.
- Paused the Fedora 45 + KDE Kickstart/Lorax implementation; retained its files for historical reference.
- Documented the current Archiso profile location and the requirement to synchronize the complete profile into Git.
- Documented the existing XZ compression configuration and the supported `mksquashfs -processors 4` profile option for the four-processor build VM.
- No ISO build was started by this documentation update.

## Historical Fedora experiment

Earlier Fedora 45 + KDE work, artifacts, and test reports are retained in repository history and existing files. They are not the active Core direction. Do not treat their build results as validation of the Archiso edition.
