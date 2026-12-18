# Fedora Core build entry point

This directory contains the first reproducible build entry point for Redro OS Core.

## Current status

The build entry point is implemented, but a complete image profile is not yet approved. The script deliberately refuses to build until the Kickstart file exists. It does not claim that an ISO has been produced or tested.

## Build host

Use a dedicated x86_64 Fedora Linux installation with working official Fedora repositories. Install the Fedora `lorax` package and its dependencies using the host's package manager. Run the build as root because image creation requires system-level access.

## Build

Set `REDRO_KS` to the reviewed Redro Core Kickstart file and optionally set `REDRO_OUTPUT_DIR`. Then run:

```bash
sudo REDRO_KS="$PWD/build/fedora/redro-core.ks" bash build/fedora/build-iso.sh
```

The script invokes `livemedia-creator` in no-virtualization mode, expects exactly one ISO in the result directory, records its exact byte size and SHA-256 checksum, and writes a build-host RPM inventory and report.

The default size ceiling is 1,699,999,999 bytes. Override it only for an explicitly documented test; do not treat a larger ISO as meeting the release target. The script never removes firmware, drivers, security components, or boot support to force the image under the limit.

## Release gates still required

- Review and validate the Kickstart syntax and package selections against the chosen Fedora release.
- Inspect the resulting ISO and verify its boot configuration.
- Test UEFI and BIOS boot where supported.
- Test live desktop, installer, networking, storage, audio, display, updates, and reboot in a virtual machine.
- Review the original Redro image assets and licensing before including them.
- Publish the ISO only after all applicable gates pass.

The build-host RPM inventory is not the installed image package manifest. A target-image package manifest must be generated from the finished image before release.
