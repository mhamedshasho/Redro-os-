# ISO Size Budget and Release Measurement

## Edition requirements

- **Redro OS Core (Fedora KDE):** strictly below **1,700,000,000 bytes** (decimal 1.70 GB).
- **Redro OS Core Light (Debian XFCE):** strictly below **1,500,000,000 bytes** (decimal 1.50 GB).

An ISO at or above its edition's limit fails acceptance. Measure the final ISO file itself; do not estimate from package download size.

## Measurement

For every release candidate, record:
- Exact file size in bytes
- Human-readable size in decimal GB
- SHA-256 checksum
- Base distribution release and image build date
- Included package manifest
- Compression and filesystem settings
- Test results and known omissions

## Trade-off policy

Do not remove essential firmware, graphics/network/storage drivers, security updates, installer functionality, accessibility, SELinux, firewall protections, or supported boot paths merely to satisfy the size target. First evaluate duplicate applications, optional language packs, unnecessary background services, and redundant assets. Keep the two editions' package selections appropriately minimal.

If a secure, usable, testable image cannot fit below its edition's target, report the actual size and explain the difference. Do not label an oversized image compliant.
