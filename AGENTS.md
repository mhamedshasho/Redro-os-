# Instructions for AI Agents and Contributors

Read this file before changing code. If a deeper directory contains another AGENTS.md, follow both. More specific guidance adds constraints but does not silently override repository safety requirements.

## Start here

1. Read README.md for product scope.
2. Read docs/PROJECT_STATUS.md for implemented work, plans, and known blockers.
3. Read docs/ARCHITECTURE.md and docs/PRODUCT_REQUIREMENTS.md before changing product behavior.
4. For Fedora Core build work, read build/core/README.md and inspect the complete Kickstart and build script.
5. Read docs/DEVELOPMENT_WORKFLOW.md before running builds or preparing releases.
6. Check the current branch, latest commit, open pull requests, and latest Actions run. Status snapshots can become stale.

## Product facts

- The active implementation is Redro OS Core: Fedora Linux 45 with KDE Plasma.
- Core Light (Debian + XFCE) is planned unless a current build definition exists and has been verified. Do not describe it as buildable merely because it appears in planning.
- Fedora and Debian remain responsible for their own kernels, package managers, security frameworks, and official update channels.
- Redro branding is dark/charcoal with red accents. Avoid blue as a dominant brand color.
- Public communication is Arabic-first. Source code, identifiers, and technical documentation may use English.
- Follow docs/WALLPAPER_POLICY.md and assets/images/README.md for artwork restrictions.

## Engineering rules

- Prefer small, reviewable changes that solve a stated requirement. Avoid unrelated refactors.
- Inspect existing code and history before replacing files. Preserve working behavior unless the task explicitly changes it.
- Never invent files, scripts, build outputs, test results, package availability, hardware support, or release status.
- Never claim a build, boot test, installation test, security check, or hardware test passed unless it was actually run and evidence is available.
- Keep Fedora and Debian package ecosystems separate.
- Prefer official upstream repositories. Third-party repositories or downloaded binaries require a documented reason, source, trust assessment, and maintenance plan.
- Do not disable SELinux, Firewalld, signature verification, security updates, or essential boot support to make a build easier.
- Do not remove firmware, drivers, accessibility features, or security components solely to meet an ISO size target.
- Keep package selection explicit and explain material additions or removals.
- Preserve upstream copyright notices, licenses, and trademarks. Redro branding must not imply upstream software was authored by Redro.
- Never add secrets, access tokens, private keys, passwords, or personal data to source control, logs, or documentation.

## High-risk files and behaviors

Treat these as safety-critical and require focused review plus test evidence:

- build/core/redro-core.ks: partitioning directives, bootloader configuration, live-user creation, sudoers, autologin, and %post behavior.
- build/core/build-iso.sh: build environment, cleanup, timeouts, output validation, ISO size checks, and boot-content checks.
- .github/workflows/**: runner permissions, privileged containers, triggers, concurrency, artifact publication, and release credentials.
- Installer behavior, disk selection, formatting, encryption, user creation, and first-boot security.

Never change partitioning, automatic disk selection, disk erase/reclaim behavior, or installer storage defaults without an explicit requirement, a disposable-VM test plan, and a clear pull-request warning. A Kickstart used by livemedia-creator is not proof of how the user-facing Anaconda installer behaves.

The passwordless redro account documented for Core is a live-session convenience only. Verify it does not become the installed system's permanent account or security policy. Do not add a reusable password to the image.

## Build and test expectations

- Validate shell changes with bash -n and relevant static checks.
- Validate Kickstart syntax with ksvalidator in the supported Fedora environment.
- Run the smallest relevant test first, then the full build when practical.
- For ISO changes, inspect final ISO contents and report exact byte size and SHA-256.
- Boot tests must identify firmware mode (UEFI/BIOS), VM configuration, and result.
- Installer tests must use a disposable virtual disk and verify target selection, permanent-user creation, reboot, and update behavior.
- File presence in an ISO is not proof that the ISO boots.
- A successful image build is not proof that installation is safe or hardware compatibility is broad.
- If a test cannot be run, state exactly why and leave it unverified.

## Branch and pull-request discipline

- Do not push documentation-only changes to a branch that triggers a long-running ISO build.
- Use focused branches such as docs/<topic> for documentation.
- Do not merge or close another contributor's pull request without explicit repository-owner authorization.
- Do not force-push shared branches or rewrite history unless explicitly requested.
- Keep pull requests focused and include motivation, files changed, test evidence, risks, and follow-up work.
- Never publish an ISO or create a release from an unverified build.

## Definition of done

A change is done when its requirement is clear, implementation is scoped, relevant checks are run or explicitly marked unavailable, documentation is updated, risks are stated, and the final report links to the exact commit or pull request.