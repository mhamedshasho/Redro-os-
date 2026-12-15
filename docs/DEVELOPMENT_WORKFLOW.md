# Development and Release Workflow

## 1. Establish current state

Before changing anything:

1. Confirm repository, branch, and latest commit.
2. Read [AGENTS.md](../AGENTS.md), [PROJECT_STATUS.md](PROJECT_STATUS.md), and relevant subsystem documentation.
3. Review open pull requests and the latest Actions runs.
4. Identify the edition and exact commit being changed.
5. Check whether the target branch triggers a long-running ISO build.

Do not base release decisions on an old status snapshot.

## 2. Focused branches

Use descriptive branch names:

- `docs/<topic>` for documentation
- `fix/<topic>` for bug fixes
- `feat/<topic>` for features
- `test/<topic>` for validation improvements

The current Core ISO workflow is triggered by pushes to `core/fedora-kde` and `work/core-iso-build`, and only selected paths trigger those push builds. Documentation-only work should use a separate branch.

## 3. Core build pipeline

The current pipeline:

1. GitHub Actions checks out the selected commit on an Ubuntu runner.
2. The workflow installs Podman and prepares an artifact directory.
3. A privileged Fedora 45 container runs `build/core/build-iso.sh`.
4. The script updates the container, installs image-building tools, validates Kickstart, and invokes `livemedia-creator`.
5. The script checks generated ISO files and writes a build report.
6. On success, the workflow uploads ISO/report artifacts.
7. Diagnostic logs and text reports are uploaded separately.

The script expects source mounted read-only at `/workspace`, results at `/results`, ISO output under `/results/iso-output`, and the main log at `/results/redro-core-build.log`.

The CI container is not equivalent to a normal Fedora desktop or the installed target system.

## 4. Local validation

For shell changes:

```bash
bash -n build/core/build-iso.sh
```

For Kickstart changes, use Fedora's `ksvalidator` with a matching `pykickstart` version. Validate package names and referenced assets. A syntax check does not prove that the full ISO build works.

Before a long build, check disk space, inode capacity, Fedora repository reachability, referenced assets, writable output paths, and source commit.

## 5. ISO verification

A successful `livemedia-creator` exit is only the first gate. For each candidate:

1. Identify the exact ISO file.
2. Inspect ISO metadata and directory contents.
3. Verify required kernel, initrd, and UEFI boot files.
4. Verify BIOS support only if the image claims it.
5. Record exact byte size and SHA-256.
6. Compare measured size with the currently agreed target.
7. Preserve the report and logs.

Do not silently remove firmware, drivers, security updates, or boot support to shrink an image. If the target is missed, report the actual size and propose safe reductions for review.

## 6. Virtual-machine validation

Use a disposable VM and virtual disk. Record hypervisor/version, guest CPU and RAM, virtual disk size, graphics settings, firmware mode, ISO filename, source commit, byte size, and SHA-256.

Test live boot, desktop login, display, keyboard, mouse, audio, networking, core applications, software center, installer launch, storage summary, installation, permanent-user setup, reboot, and updates.

Never test an unverified installer on a disk containing important data. Never claim installer safety based only on Kickstart syntax or a successful live boot.

## 7. Release candidate evidence

A release candidate must include:

- Source commit and build run URL
- ISO filename, exact byte size, and SHA-256
- Package manifest or inventory
- UEFI/BIOS boot results
- VM installation and first-boot results
- Update test result
- Known limitations and unsupported hardware notes
- License and asset review status

A GitHub Actions artifact is a build output, not automatically a release. Publish only after mandatory validation gates pass.