# ISO Size Budget and Release Measurement

## Binding release ceiling

The current requested maximum is **strictly less than 2,000,000,000 bytes** (decimal 2 GB).

- 1,999,999,999 bytes: passes the size ceiling.
- 2,000,000,000 bytes or more: fails.
- Do not confuse decimal GB with GiB.
- Measure the final ISO file itself, not package download size or the temporary disk image.

This 2 GB requirement supersedes older 1.70 GB wording in earlier project notes. PR #2 implements the strict decimal 2 GB check but remains unmerged; the active Core build branch must be reconciled with that implementation.

## Required evidence

For every release candidate, record:
- Exact file size in bytes and decimal GB
- SHA-256 checksum
- Base distribution release and build commit
- Package manifest and package-group expansion
- Build logs and validation output
- UEFI and legacy BIOS boot results, where supported
- VM installation, first-boot, user/security, reboot, and update test results
- Known limitations

## Optimization policy

Optimize package selection before considering risky system changes:
1. Inspect the complete installed package manifest and package-group expansion.
2. Identify duplicate applications, optional large applications, unused services, redundant language packs, and unnecessary assets.
3. Replace broad package groups with a carefully reviewed minimal desktop profile only when all required desktop functionality remains available.
4. Keep kernel, bootloader, firmware, graphics/network/storage drivers, Wi-Fi support, security updates, SELinux, firewall, accessibility, installer, and recovery capability.
5. Rebuild and compare measured size after each controlled change.

Do not remove essential components, disable security, or weaken boot validation merely to pass the size check. If a usable and secure ISO cannot fit, report the actual size and trade-offs rather than claiming compliance.
