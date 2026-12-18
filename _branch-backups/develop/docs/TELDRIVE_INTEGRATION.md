# Teldrive Integration

## Decision

Teldrive is the selected Telegram-backed cloud-storage application for Redro OS. Use the upstream Teldrive project; do not create a parallel Telegram uploader, storage protocol, or replacement web interface.

Upstream project: https://github.com/tgdrive/teldrive  
Official documentation: https://tgdrive.github.io/teldrive/

## What Teldrive provides

Teldrive provides a web interface, HTTP API, and rclone integration, with Telegram used as the backing file store. Its documented deployment requires a Telegram account and PostgreSQL. It can be deployed with Docker/Podman or installed as a Linux binary.

## Redro OS integration requirements

- Keep Teldrive optional. Redro OS must install, boot, update, and operate normally without Telegram, PostgreSQL, or an internet connection.
- Prefer the upstream supported deployment and upgrade paths. Do not fork or reimplement Teldrive unless a concrete compatibility requirement is demonstrated.
- Provide a discoverable application entry or welcome-screen shortcut that opens the Teldrive web interface when the user has configured an instance.
- Provide an optional guided setup path for users who choose to host Teldrive locally. Explain that a working instance needs PostgreSQL and Telegram account authorization.
- Support connecting to an existing remote Teldrive instance; do not force local hosting.
- Use the upstream HTTP API or rclone integration for any future file-manager integration. Do not scrape the web interface.
- Do not start a local Teldrive service automatically unless the user explicitly enables it.
- Do not include user-specific Telegram sessions, API tokens, database passwords, encryption keys, or Teldrive configuration secrets in the ISO, repository, logs, screenshots, or support bundles.
- Store credentials with the user's permissions and use restrictive file permissions for service configuration. Never put secrets in command-line arguments or desktop launch files.
- Explain that Telegram account or service availability can affect access to stored files. Users must keep independent backups of important data and securely back up Teldrive's database, signing material, and encryption keys.

## Installation and deployment choices

1. **Connect to an existing instance:** preferred for users who already operate Teldrive. The user supplies the instance URL and signs in through Teldrive's normal authentication flow.
2. **Optional local deployment:** offer upstream Docker/Podman deployment as the straightforward supported route. PostgreSQL is a required dependency; show the resource and maintenance implications before enabling it.
3. **Optional binary deployment:** offer the official Linux binary for advanced users. The binary installer does not install PostgreSQL, create the application configuration, or configure a background service; those steps must be handled explicitly.

Do not silently install Docker, PostgreSQL, or a persistent server as part of the base ISO.

## Delivery phases

### Phase 1 — Documentation and decision
- Record Teldrive as the selected cloud-storage application.
- Link to the official upstream installation, configuration, security, and backup documentation.
- Keep the base desktop independent of Teldrive.

### Phase 2 — User-facing integration
- Add a Redro welcome-screen entry for Teldrive.
- Let users open an existing Teldrive instance in the browser.
- Add a guided optional local setup only after the deployment workflow is tested on both supported editions.

### Phase 3 — File-manager workflow
- Evaluate upstream rclone integration for mounting or syncing a configured Teldrive account.
- Make mounts user-initiated and clearly distinguish remote files from local files.
- Test interrupted transfers, large files, reconnects, permissions, and safe unmounting before enabling the feature by default.

## Acceptance checks

- A clean Redro installation works with no Teldrive configuration.
- The user can choose to connect an existing instance without enabling local services.
- Optional local setup reports missing PostgreSQL/container prerequisites clearly and does not weaken system security.
- Secrets are not exposed in process listings, logs, repository files, or world-readable configuration.
- Remote storage failures do not block login, desktop startup, local file access, or OS updates.
- File-manager integration is not advertised until transfer and recovery tests pass.
