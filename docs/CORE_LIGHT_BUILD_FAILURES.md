# Core Light build failure record

## Debian Trixie package resolution

The previous Core Light build attempt (workflow run 49791352881) failed during the live-build package installation phase.

The captured output identified these unavailable package names in the configured Debian Trixie repositories:
- `neofetch`
- `live-installer`

The project already configures the supported Debian live installer integration with `lb config --debian-installer live`; a separate package named `live-installer` is not required by that configuration.

The build also logged certificate verification errors while contacting the Debian Security archive. The Core Light profile now uses the official `security.debian.org` Trixie Security archive over HTTP during bootstrap. APT's signed Release metadata and package signature verification remain enabled; no `trusted=yes`, unauthenticated package option, or global TLS-verification bypass is configured.

## Changes made on the repair branch

- Replaced Neofetch with Fastfetch and updated the terminal branding hook.
- Removed the unavailable `live-installer` package while preserving `--debian-installer live`.
- Updated the Debian Security archive entry.
- Added package-list regression checks and integrated them before the ISO build.
- Added shell syntax and whitespace validation to the GitHub Actions workflow.

## Validation state

- Package-list regression test: passed in GitHub Actions.
- Shell syntax checks: passed in GitHub Actions.
- Debian ISO build: running; final result not yet available.
- ISO size below 1.50 GB: not yet verified.
- BIOS/UEFI boot, installation, XFCE session, updates, and hardware tests: not yet performed.

Do not publish this repair as a release until the build and required live/install tests complete successfully.
