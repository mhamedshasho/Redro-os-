# Building Redro OS Core

## Build target

- Edition: Redro OS Core
- Base: Fedora Linux 45
- Desktop: KDE Plasma
- Architecture: x86_64
- Image builder: Fedora Kickstart + Lorax `livemedia-creator`
- ISO limit: strictly below 2,000,000,000 bytes

The authoritative package and image definition is `build/core/redro-core.ks`. The reproducible build wrapper is `build/core/build-iso.sh`.

## Build policy

ISO builds are manual-only. Finish the full source implementation, review the package dependency graph, and pass source-level checks before dispatching one consolidated build. Do not trigger a new ISO build for individual commits or documentation changes.

The GitHub Actions workflow is `.github/workflows/build-core-iso.yml`. Dispatch it from the Actions page on the intended engineering branch only after the implementation-ready checklist is approved.

## Outputs

The workflow publishes:
- ISO file
- `BUILD-REPORT.txt`
- `ISO-VALIDATION.txt`
- ISO file listing and El Torito report
- Exact target RPM manifest, names and installed-size report
- Build context and diagnostic logs

The build report records the source commit, Fedora release, architecture, exact ISO byte size, SHA-256, package inventory, and structural validation result.

## Important boundaries

A successful image build does not prove that the live desktop, installer, installed system, or physical hardware works. Those require the separate validation process in `docs/TESTING.md`.
