# GitHub Copilot Instructions

Follow the repository-wide instructions in [AGENTS.md](../AGENTS.md). Before editing, read [README.md](../README.md), [docs/PROJECT_STATUS.md](../docs/PROJECT_STATUS.md), and the relevant subsystem documentation.

Repository facts:
- Active implementation: Fedora Linux 45 + KDE Plasma (Redro OS Core).
- Debian + XFCE Core Light is planned until a build and installer are implemented and tested.
- Keep Fedora and Debian package ecosystems separate.
- Preserve upstream security defaults and official update channels.
- Do not claim build, boot, installation, or hardware tests passed without evidence.

High-risk areas:
- Kickstart partitioning and installer storage behavior.
- Live-session account, autologin, and sudo policy.
- Bootloader and initramfs generation.
- Privileged CI containers and workflow permissions.
- ISO size checks and artifact publication.

Do not change disk partitioning, erase/reclaim behavior, permanent-user security policy, or CI permissions without a documented requirement and focused review. Installer/storage changes require disposable-VM test evidence. Keep changes small, update documentation, and state what could not be tested.

When responding to a task, report the exact files changed, checks run, results, risks, and remaining work.