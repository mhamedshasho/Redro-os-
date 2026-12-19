# Redro OS

Redro OS is a beginner-friendly Linux desktop project designed to make the transition from Windows straightforward. It customizes established Linux distributions and native desktop applications with a consistent Redro identity and familiar workflows.

## Official editions

| Edition | Base distribution | Desktop environment | Focus |
|---|---|---|---|
| Redro OS Core | Fedora Linux 45 | KDE Plasma | Full-featured everyday desktop |
| Redro OS Core Light | Debian GNU/Linux | XFCE | Lower-overhead desktop for older or resource-limited PCs |

The editions share a visual identity but remain technically independent. Each uses its own upstream repositories, package manager, build configuration, and update path. Redro is a native Linux project, not a Windows derivative; Windows application compatibility is not guaranteed.

## Current release status

**Latest published image: Redro OS Core ISO 57 (Experimental prerelease).**

- Base: Fedora Linux 45, KDE Plasma, x86_64.
- ISO size: **1,946,347,520 bytes** (1.946 GB decimal).
- SHA-256: `8eb6be991f57a88a74432a972d244b019bda356ecdf5c03300e08e98f4aa2628`.
- Build: [GitHub Actions run #57](https://github.com/mhamedshasho/Redro-os-/actions/runs/49773868722).
- Release: [Redro OS Core ISO 57 (Experimental)](https://github.com/mhamedshasho/Redro-os-/releases/tag/redro-core-iso-57).
- The release contains `boot.iso`, `boot.iso.torrent`, `SHA256SUMS`, and `TORRENT-SHA256SUMS`.

ISO 57 passed the automated build/structure and strict decimal 2 GB size checks recorded for that release. It has **not** passed a documented graphical desktop boot test. The latest completed boot test referenced by the project is QEMU #15 on ISO 49 (16 December 2026), which failed the desktop-detection gate in BIOS and UEFI. Diagnostic run #19 (17 December 2026) also targeted ISO 49 and skipped its BIOS/UEFI boot steps; it does not validate ISO 57.

Anaconda installation, installed-system security, permanent-user creation, installed-system updates, physical hardware compatibility, and Core Light are not yet validated. ISO 57 is not a stable release. Test it only in a disposable virtual machine; do not install it over a disk containing important data.

## Size requirements

- Core ISO: strictly below **2,000,000,000 bytes** (decimal 2 GB).
- Core Light target: below **1.5 GB**, without removing essential firmware, drivers, security, accessibility, networking, installer, or recovery support.

Measure the final ISO file itself in bytes. See [docs/ISO_SIZE_BUDGET.md](docs/ISO_SIZE_BUDGET.md).

## Updates and release cadence

Core follows official Fedora repositories and Core Light follows official Debian repositories. Security updates remain enabled, and the two package ecosystems must never be mixed.

Routine upstream updates should be batched rather than producing an ISO for every commit. The working policy is to consider a refreshed ISO after up to 15 accumulated updates, or sooner for a critical security, boot, installer, or data-integrity fix. Every image must be tied to its source commit, build run, checksum, and test evidence. Experimental builds remain prereleases until all release gates are satisfied and the project owner explicitly approves the release.

## Native desktop experience

The project targets a familiar, accessible desktop with native Linux components. The Redro Welcome Center is specified as a native Qt 6 / QML / C++ application—not a website or WebView—with first-use guidance and a user-controlled autostart preference. Features must not be described as shipped until they are packaged and tested in the relevant image.

## How development works

- **Project owner:** sets priorities, reviews evidence, tests release candidates, and gives final release approval.
- **Engineering assistants (including ChatGPT and Manus):** inspect the repository, plan and implement scoped changes, run checks, update documentation, and report exact results. They do not approve stable releases on the owner's behalf.
- **GitHub:** remains the canonical source for code, issues, decisions, commits, and releases.
- **GitHub Actions:** runs repeatable checks/builds and deploys the website. Website-only changes should not require an ISO rebuild.

See [docs/PROJECT_WORKFLOW.md](docs/PROJECT_WORKFLOW.md) for branch responsibilities, task cycle, release rules, Welcome Center requirements, and handoff format.

## Key documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Product requirements](docs/PRODUCT_REQUIREMENTS.md)
- [ISO size budget](docs/ISO_SIZE_BUDGET.md)
- [Project workflow and collaboration](docs/PROJECT_WORKFLOW.md)
- [Website documentation](docs/README.md)

## Safety and licensing

Test experimental ISOs in disposable virtual machines. Verify installer targets and installed-system security before any real installation. Preserve upstream licenses, copyright notices, trademarks, and attribution for all packages and visual assets.

## Project links

- [GitHub repository](https://github.com/mhamedshasho/Redro-os-)
- [Active Core development branch](https://github.com/mhamedshasho/Redro-os-/tree/work/core-iso-build)
- [Official website](https://mhamedshasho.github.io/Redro-os-/)
- [Experimental ISO 57 release](https://github.com/mhamedshasho/Redro-os-/releases/tag/redro-core-iso-57)
