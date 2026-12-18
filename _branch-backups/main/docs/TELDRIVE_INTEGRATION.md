# Teldrive Integration

## Decision

Teldrive is the selected Telegram-backed cloud-storage application for Redro OS. Use the upstream Teldrive project; do not create a parallel Telegram uploader, storage protocol, or replacement web interface.

Upstream: https://github.com/tgdrive/teldrive  
Documentation: https://tgdrive.github.io/teldrive/

## Capabilities and requirements

Teldrive provides a web interface, HTTP API, and rclone integration, using Telegram as its backing file store. A deployment requires a Telegram account and PostgreSQL. Upstream supports Docker/Podman and Linux binary deployment.

## Redro OS requirements

- Teldrive is optional. The OS must install, boot, update, and operate normally without Telegram, PostgreSQL, or internet access.
- Prefer upstream releases, configuration, and upgrade procedures. Do not fork or reimplement Teldrive without a demonstrated need.
- Allow users to connect to an existing Teldrive instance.
- Offer local hosting only as an explicit optional setup. Explain the PostgreSQL and Telegram requirements.
- Do not silently install Docker, Podman, PostgreSQL, or a persistent server in the base ISO.
- Do not start a local Teldrive service automatically unless the user enables it.
- A future file-manager integration must use the upstream HTTP API or rclone, not scrape the web interface. Keep mounts user-initiated.
- Never place Telegram sessions, tokens, database passwords, signing keys, encryption keys, or user configuration secrets in the ISO, repository, logs, screenshots, or support bundles.
- Store service configuration with restrictive permissions. Never expose secrets in command-line arguments or desktop launch files.
- Explain that Telegram/account/service availability can affect file access. Important files require independent backups. Teldrive database and cryptographic material must also be backed up securely.

## Fedora KDE launcher

The Fedora KDE build includes a Teldrive menu entry. It opens the configured instance URL from `~/.config/redro/teldrive-url`. If that file is absent, it checks the local default at `http://127.0.0.1:8080`; when no local service responds, it opens the upstream quick-start guide.

To connect an existing instance, create the configuration file with the instance base URL:

```bash
mkdir -p ~/.config/redro
printf '%s\\n' 'https://your-teldrive.example' > ~/.config/redro/teldrive-url
chmod 0600 ~/.config/redro/teldrive-url
```

The URL file must contain only the instance URL, not usernames, passwords, access tokens, or other secrets. The launcher does not install or start a Teldrive server.

## Integration sequence

1. Keep the base desktop independent of Teldrive and link to upstream documentation.
2. Add a welcome-screen/application entry that opens the user's configured instance.
3. Test an optional local deployment flow on each edition before offering it broadly.
4. Evaluate rclone-based mounting or syncing only after interrupted transfers, large files, reconnects, permissions, and safe unmounting are tested.

## Acceptance checks

- A clean installation works without Teldrive configuration.
- Users can connect to an existing instance without enabling local services.
- Optional setup clearly reports missing PostgreSQL/container prerequisites and does not weaken system security.
- Remote storage failures never block login, desktop startup, local files, or OS updates.
- File-manager integration is not advertised until transfer and recovery tests pass.
