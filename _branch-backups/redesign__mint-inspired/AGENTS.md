# Repository Instructions for AI Coding Agents

Read these files before changing code:
1. `MANUS_HANDOFF.txt`
2. `BUILD_FAILURE_HISTORY.txt`
3. `MANUS_EXECUTION_PLAN.txt`
4. `OWNER_AUTHORIZATION.txt`
5. `RELEASE_GATES.txt`
6. `docs/ARCHITECTURE.md`, `docs/PRODUCT_REQUIREMENTS.md`, and `docs/ISO_SIZE_BUDGET.md`

## Mission

Finish Redro OS as a usable, installable Linux distribution. The immediate priority is a verified Redro OS Core ISO based on Fedora 45 + KDE Plasma. Do not spend the available engineering allocation on cosmetic documentation while the ISO build is still blocked.

## Branch discipline

The default branch is `main`, but it is not the active Core build branch. Do not assume the default branch contains the latest build implementation.

- Current Core integration branch: `work/core-iso-build` (base commit at handoff: `b65be7621aaf6b9f4c7615cdb50b91a950a3c727`).
- Core ISO output/diagnostics fix: PR #5, branch `fix/core-lmc-diagnostics`, current head at handoff: `35ee30cf6f4f933b1fc619fc781951d0b7f343ee`.
- Strict 2 GB size policy: PR #2, branch `fix/core-iso-under-2gb`, head: `519b1100334ff2b2a0077dc3dc3649841227d928`.
- Agent/contributor docs: PR #3, branch `docs/ai-developer-onboarding`, head: `05cda7588b77fb750d9addfeacbc087adacec93f`.
- Fedora edition branch: `core/fedora-kde`.
- Debian XFCE edition branch: `core-light/debian-xfce`.

Fetch current GitHub state before acting; these refs can move. Compare the relevant branches and integrate the required changes without losing working fixes. Do not create a competing implementation when an existing PR already contains the needed work.

## Owner authorization

The repository owner explicitly authorizes Manus to work autonomously and modify project files as needed, including source code, build scripts, Kickstart, package selections, CI workflows, documentation, assets, and project structure. Manus may create branches, commits, pull requests, update them, and merge its own changes when the changes are validated and the target branch is appropriate. The owner has approximately 2,000 Manus credits allocated and wants this allocation used productively to complete the project. See `OWNER_AUTHORIZATION.txt`.

Do not stop for routine implementation choices or ask for approval for ordinary code changes. Make technically sound decisions, test them, document evidence, and continue. Do not waste credits on repeated status summaries or cosmetic work that does not move the release forward.

Never expose, invent, or commit credentials, API keys, access tokens, private personal data, or secrets. Do not delete the repository, erase branch history, force-push shared branches, or make changes to the owner's real disks or personal computer. Use disposable virtual disks for installer testing. Do not create paid infrastructure or incur external charges without explicit owner approval.

## Engineering requirements

- Keep Fedora and Debian editions independent. Never mix their package repositories or package managers.
- Prefer reproducible builds and upstream-supported tooling.
- Keep security updates, SELinux, firewall, kernel, firmware, graphics/network/storage drivers, Wi-Fi, accessibility, and supported boot paths.
- Current ISO ceiling: strictly less than 2,000,000,000 bytes. Exactly 2,000,000,000 bytes fails.
- Optimize package selection carefully; do not remove essential support just to hit the size target.
- Keep the live-session convenience account separate from the installed-system security model.
- Treat Kickstart storage directives as high-risk until the actual installer flow is tested in a disposable VM.
- Do not claim an ISO is bootable, installable, secure, compatible, or release-ready without evidence.
- Every release candidate needs exact byte size, SHA-256, build commit, logs, and test results.
- Redro identity: charcoal/black with red accents, approved artwork, Arabic-friendly UX and RTL readiness where practical. Follow the existing architecture and product requirements.

## Required working style

1. Inspect current branches, PRs, Actions runs, build scripts, package manifests, and artifacts.
2. Identify the first failing command from logs, not just the final exit code.
3. Make the smallest useful change, then run focused checks and a real CI build.
4. Continue to the next task while long-running tests execute when the environment permits.
5. Preserve diagnostics for every failed build.
6. Update the handoff/status files when material facts change.
7. Keep working autonomously until a real ISO candidate and the required validation evidence exist, or a genuine external blocker prevents further progress.
