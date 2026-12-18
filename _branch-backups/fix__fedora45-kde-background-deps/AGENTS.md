# AI Agent Instructions

Read the canonical handoff documents on the default branch before editing:
- https://github.com/mhamedshasho/Redro-os-/blob/main/AGENTS.md
- https://github.com/mhamedshasho/Redro-os-/blob/main/MANUS_HANDOFF.txt
- https://github.com/mhamedshasho/Redro-os-/blob/main/BUILD_FAILURE_HISTORY.txt
- https://github.com/mhamedshasho/Redro-os-/blob/main/MANUS_EXECUTION_PLAN.txt
- https://github.com/mhamedshasho/Redro-os-/blob/main/OWNER_AUTHORIZATION.txt
- https://github.com/mhamedshasho/Redro-os-/blob/main/RELEASE_GATES.txt

This branch is the active Core engineering branch, not the default branch. The owner authorizes Manus to autonomously inspect, edit, build, test, commit, create/update PRs, and merge validated changes as needed. Approximately 2,000 Manus credits are allocated and should be used productively to finish the project. Do not stop for routine approvals.

Immediate mission: complete Fedora 45 + KDE Core ISO. Build #31 generated a top-level boot.iso of 4,285,315,072 bytes (4.285 GB), SHA-256 59e19124ca12340c3a3f8c84ead1d78d9d0d69af3933a99980ccfa9e09fa2367, but failed with exit code 5 after the build report; no successful ISO artifact or VM test exists. Inspect diagnostics artifact 16887420581 and isolate the exact failing command.

Integrate the --iso-only and diagnostic improvements from PR #5 with the strict <2,000,000,000-byte limit and mandatory UEFI validation from PR #2. The current PR #5 script still has a 1.70 GB threshold; PR #2 has the correct 2 GB check but old output discovery. Do not lose either fix. Inspect package-group expansion and package sizes; the current @kde-desktop-environment profile produced an oversized ISO. Reduce size without removing essential firmware, drivers, kernel, Wi-Fi/network, audio, accessibility, installer, SELinux, firewall, security updates, or boot support.

Test installer behavior only in a disposable VM disk. Verify live-session autologin and passwordless sudo do not leak into the installed system. Never test on the owner's real disks. Never commit secrets, delete repository branches/history, or force-push shared history. Never claim build/boot/install success without evidence.
