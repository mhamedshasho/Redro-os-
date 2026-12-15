# Contributor Task Board

This is a practical starting point for developers, Linux testers, designers, translators, and documentation contributors. Check linked issue and pull-request status before starting; this list is a guide, not a live issue tracker.

## P0 — Unblock the Core ISO

### Diagnose the missing ISO output

**Tracking issue:** [#4 — Investigate Core ISO build output](https://github.com/mhamedshasho/Redro-os-/issues/4)

**Who can help:** Fedora, Lorax, Anaconda, xorriso, and shell scripting developers.

- Reproduce the failure on the exact source commit when practical.
- Trace complete `livemedia-creator` and Lorax output around `Building boot.iso`.
- Capture the real subprocess exit status and stderr, not only the wrapper script's final status.
- Preserve the temporary workspace and relevant generated files when a build fails.
- Identify why no ISO is written to `/results/iso-output`.
- Propose a minimal fix with evidence and a regression check.

Known evidence: Build #30 entered `Building boot.iso`, then the build script exited with code 20 because its post-build check found no `.iso` in the result directory. That identifies the immediate condition, not the underlying Lorax failure.

### Improve build diagnostics

**Who can help:** CI and shell developers.

- Make failure logs identify the exact stage and command.
- Preserve relevant temporary output on failure without uploading secrets.
- Keep diagnostic artifacts separate from successful ISO artifacts.
- Ensure timeout, cancellation, and command failures return distinct, meaningful statuses.

## P1 — Validate the first bootable ISO

**Who can help:** Fedora users and Linux desktop testers.

Once a verified ISO artifact exists:

- Boot it in a disposable UEFI virtual machine.
- Record hypervisor, VM resources, firmware mode, ISO commit, size, and SHA-256.
- Test login, KDE, display, keyboard, mouse, audio, networking, Wi-Fi, and included applications.
- Test Discover and system updates.
- Report exact steps and attach sanitized logs/screenshots.
- Do not install on a real disk containing important data.

## P1 — Verify installer and account isolation

**Who can help:** Anaconda/Kickstart and Linux security developers.

- Install only to a disposable virtual disk.
- Confirm the installer acts only on the selected target.
- Verify permanent-user creation and password policy.
- Confirm live-session autologin and passwordless sudo do not persist into the installed system.
- Verify reboot and update behavior.
- Document every untested path.

Do not change partitioning or disk-erasure defaults without explicit approval and reproducible disposable-VM evidence.

## P2 — Improve Arabic onboarding

**Who can help:** Arabic writers, translators, and Linux educators.

- Review public-facing wording for clear Syrian/Arabic terminology.
- Write a beginner-friendly explanation of live session vs installed system.
- Prepare safe VM testing instructions for new testers.
- Keep commands and package names technically exact.
- Avoid claiming the project is release-ready before its acceptance gates pass.

## P3 — Plan Core Light independently

**Who can help:** Debian and XFCE developers.

- Propose a supported Debian stable base and package profile.
- Design an independent build pipeline and installer configuration.
- Reuse shared Redro artwork and product requirements only.
- Keep Debian and Fedora repositories, package names, and tooling separate.
- Validate the new edition independently before calling it implemented.

## How to submit work

1. Read [AGENTS.md](../AGENTS.md), [CONTRIBUTING.md](../CONTRIBUTING.md), and [DEVELOPMENT_WORKFLOW.md](DEVELOPMENT_WORKFLOW.md).
2. Check open issues and pull requests before starting.
3. Use a focused branch and a focused pull request.
4. Include exact test evidence, risks, and anything you could not test.
5. Never include passwords, tokens, private keys, or personal data in commits or logs.
