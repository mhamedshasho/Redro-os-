# Redro OS — Development and Collaboration Workflow

This document defines how the project owner, engineering assistants, GitHub repository, and GitHub Actions work together. The repository is the source of truth; chat messages and local working copies are not substitutes for committed project state.

## 1. Responsibilities

### Project owner — محمد
The project owner is the product owner and final acceptance authority. Responsibilities:
- Set priorities, user experience goals, edition scope, and release requirements.
- Approve changes that affect product direction, default applications, branding, installer behavior, security, or release policy.
- Review screenshots, build summaries, test evidence, and known limitations.
- Test release candidates in a disposable virtual machine or on explicitly approved test hardware.
- Give the final approval before an experimental or stable ISO is announced as a project release.

The owner does not need to write or manually edit every line of code. Engineering assistants should explain decisions in clear language and provide exact links and test instructions.

### Engineering assistants — ChatGPT, Manus, and other authorized contributors
Assistants may inspect, plan, implement, test, document, and review project changes. They must:
- Inspect the current branch, relevant files, recent commits, and workflow status before editing.
- Reuse the current architecture and upstream tools instead of rebuilding unrelated parts.
- Work in a focused branch or task scope; preserve unrelated user changes.
- Make complete, reviewable changes and update documentation when behavior changes.
- Run the relevant checks and report exact outcomes: passed, failed, skipped, blocked, or not run.
- Never claim an ISO boots, installs, updates, or supports hardware without corresponding evidence.
- Never publish a stable release or make a product-direction decision on the owner's behalf.

### GitHub and GitHub Actions
- GitHub is the canonical source for code, decisions, documentation, issues, releases, and test evidence.
- GitHub Actions performs repeatable automation: checks, builds, artifact generation, and website deployment.
- Build logs and artifacts must be linked to the exact source commit.
- Secrets belong in GitHub Actions secrets or the relevant secure settings, never in the repository.

## 2. Repository and branch responsibilities

| Area | Purpose |
|---|---|
| `main` | Canonical documentation, approved project state, and the source branch for the public website. |
| `work/core-iso-build` | Active Arch-based Core build and diagnostic work (verify actual branch contents before changing build scripts). |
| `core/arch-kde` | Suggested focused Core KDE development branch name; create only if needed. |
| `core-light/arch-xfce` | Suggested separate Arch XFCE Core Light development branch name; create only if needed. |
| `fix/*` | Narrow bug fixes and diagnostics. |
| `docs/*` | Documentation and website-only work. |

Do not merge an experimental branch into `main` merely because it builds. First reconcile it with the current architecture and acceptance gates. Both editions use Arch Linux. Keep their package manifests, build profiles, desktop configurations, and artifacts separate; do not introduce repositories or package managers from other Linux distributions.

For a new task:
1. Start from the correct current branch and inspect its status.
2. Use a focused branch for changes that need review.
3. Keep commits scoped and descriptive.
4. Open a pull request when the change affects the canonical build, installer, security, or release behavior.
5. Merge only after relevant checks and review are complete.

Never force-push, reset, delete branches, or overwrite unrelated work as a shortcut.

## 3. Normal task cycle

1. **Request:** The owner describes the desired outcome and any constraints.
2. **Inspection:** The assistant checks the repository, active branch, current implementation, open failures, and relevant documentation.
3. **Plan:** The assistant states the smallest safe implementation plan. Ask a question only when a missing decision blocks progress.
4. **Implementation:** Make the requested change without silently expanding scope.
5. **Verification:** Run relevant static checks, unit/integration checks, build checks, or VM checks. Do not wait idle during independent long-running tests; continue safe documentation or review work.
6. **Evidence:** Record commands, workflow run links, artifact identifiers, logs, and exact results.
7. **Owner review:** Present the result and any remaining limitations for the owner's acceptance.
8. **Release:** Publish only after the required gates and explicit owner approval.

A documentation-only change should not trigger a full ISO build. Website deployment and OS image building are separate workflows. Prefer path filters or manual dispatch for expensive ISO builds; confirm the actual workflow configuration before relying on this behavior.

## 4. Edition architecture

| Edition | Base | Desktop | Update source | Status |
|---|---|---|---|---|
| Redro OS Core | Arch Linux | KDE Plasma | Official Arch Linux repositories via pacman | Current main edition; verify current ISO before release. |
| Redro OS Core Light | Arch Linux | XFCE | Official Arch Linux repositories via pacman | Separate lightweight edition; must be validated independently. |

Both editions use Arch Linux and pacman. Do not mix in repositories or package managers from other Linux distributions. Keep official repository signatures and keyring verification enabled; update the system coherently using supported Arch practices.

### Image size budgets
- Core: strictly below 2,000,000,000 bytes (decimal 2 GB).
- Core Light: target below 1.5 GB, subject to retaining a usable XFCE desktop, Arch installation/live tooling, firmware, drivers, accessibility, and security support.
- Measure the final ISO in bytes. Do not remove essential components or weaken security just to satisfy a size target.

## 5. Updates and ISO release cadence

- Normal security and bug-fix updates should continue through the official Arch Linux repositories using pacman for both editions. Treat Arch as a rolling release: review package announcements when relevant, keep the keyring current, and avoid partial upgrades.
- Do not create a new ISO for every source-code commit, website edit, or routine package update.
- Batch routine upstream updates; the working project policy is to consider a refreshed ISO after up to 15 accumulated updates, or earlier when a critical security, boot, installer, or data-integrity fix requires it.
- Every ISO must map to a specific source commit, build run, package manifest, checksum, and test report.
- Use the project's calendar-style release labels (for example `2026.1`, with additional numeric segments for follow-up fixes) and mark beta/experimental builds clearly. Do not imply that a version is stable merely because it has a version number.
- Experimental builds remain prereleases. A stable release requires all mandatory acceptance gates and the owner's explicit approval.
- Where available, publish the ISO, matching BitTorrent file, and SHA-256 checksum files together. Keep the torrent and ISO names consistent.

## 6. Welcome Center requirements

The Redro Welcome Center is a native Linux desktop application, not a website or a WebView wrapper.

- Technology direction: Qt 6, QML, and C++ with native desktop integration.
- Provide a clear dashboard, first-use tutorial, getting-started guidance, application discovery, appearance/help links, update guidance, and project/about information.
- Include a user-controlled “Start automatically on login” setting. The user must be able to turn it on or off and reopen the Welcome Center manually.
- Store the preference per user; changing it must not require administrator privileges.
- Preserve the existing native launcher integration and avoid duplicate system utilities.
- Do not claim a feature is shipped until it is present in the relevant branch, packaged into the image, and tested in a live session.

## 7. Website workflow

The official website is a static Arabic-first site in `docs/`:
- `docs/index.html` — page structure and Arabic content.
- `docs/site.css` — responsive visual system.
- `docs/site.js` — small progressive-enhancement interactions.
- `docs/assets/images/` — optimized website image assets.

The current Pages workflow is `.github/workflows/pages.yml`. It deploys the `docs/` directory from `main` using GitHub Actions. Keep website deployment on Actions; do not switch to a manual local upload process.

When editing the website:
- Keep Arabic RTL as the primary layout and provide readable English technical names.
- Use Redro charcoal/black, white, and red as the brand palette.
- Keep mobile navigation, keyboard focus, semantic HTML, reduced-motion support, and responsive layouts working.
- Show real release data and link to the exact release and test records.
- Clearly label planned, experimental, unverified, and stable states.
- Use genuine screenshots only; do not present artwork or mockups as screenshots of a running desktop.

## 8. Required evidence and handoff

For each substantial task, the assistant's report must include:
- Files and behavior changed.
- Branch and commit or pull-request link.
- Checks run and their exact status.
- Build or release link, if one was produced.
- What the owner should review or test next.
- Known limitations and any work deliberately not performed.

For an ISO candidate, record at minimum:
- Base distribution and version, architecture, source commit, workflow run, exact byte size, and SHA-256.
- ISO structure and boot-entry checks.
- BIOS/UEFI VM boot results where supported.
- Desktop session, network, storage, audio, graphics, installer, permanent-user security, reboot, and installed-system update results.
- Known limitations and whether the owner has approved the release.

## 9. Safety and change control

- Use disposable virtual machines and virtual disks for installer and disk-related tests.
- Never run destructive partitioning or installation commands against the owner's real disks.
- Never include passwords, tokens, private keys, or personal credentials in commits, logs, screenshots, or website content.
- Keep live-session convenience settings separate from installed-system security settings.
- Preserve upstream notices and review licenses for packages, themes, icons, fonts, wallpapers, and other assets.
- If a check fails, stop the release path, document the failure, and fix the root cause before claiming completion.
