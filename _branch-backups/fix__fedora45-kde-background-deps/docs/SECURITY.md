# Redro OS Core Security

## Upstream security model

Redro OS Core retains Fedora's native package manager and official Fedora repositories. Fedora security and package updates remain the source of operating-system maintenance; Redro does not replace Fedora's package-signature verification or security infrastructure.

The image configuration enables:
- SELinux in enforcing mode.
- firewalld.
- NetworkManager.
- Fedora's native kernel and package update mechanisms.

Redro Update Center opens KDE Discover's update view, which uses the Fedora package/update backend. The underlying Fedora repositories and package signatures remain authoritative.

## Live-session account

The experimental live image configures an automatically signed-in `redro` session with a passwordless live-session sudo rule so the user can launch the installer. This is a live-media convenience only. It must not be copied into an installed system.

The installed-system security gate remains open until a disposable VM installation proves:
- A separate permanent user is created through Anaconda.
- The live account's empty password and autologin do not persist.
- Passwordless live sudo does not persist.
- SELinux remains enforcing and firewalld remains enabled.

## Reporting

Do not publish secrets, private logs containing personal data, or exploit details in public issues. Report suspected security problems privately to the project maintainer before public disclosure. A verified security contact address must be published before the project claims a formal security-response process.
