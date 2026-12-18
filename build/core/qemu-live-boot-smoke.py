#!/usr/bin/env python3
"""Boot an explicitly identified Redro Core ISO in QEMU and require a visible KDE desktop.

The guest receives a read-only optical ISO, no network interface, and no hard
 disk. UEFI mode uses a disposable copy of OVMF variables in the output folder.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
import socket
import subprocess
import sys
import time
from pathlib import Path
from typing import Any, Callable

BOOT_CHECKPOINT_SECONDS = (15, 60, 180, 300, 540)
# Seconds a TTY command is given to finish drawing before its screenshot.
CONSOLE_COMMAND_SETTLE_SECONDS = 5
# Read-only commands run on the live TTY after the identity probe.
TTY_DIAGNOSTIC_COMMANDS = (
    "systemctl status sddm.service --no-pager -l",
    "journalctl -b -u sddm.service --no-pager -n 25",
    "ls /usr/share/xsessions",
    "ls /usr/share/wayland-sessions",
    "ls /usr/share/sddm/themes",
    "rpm -q sddm sddm-breeze plasma-workspace plasma-workspace-x11 kwin-x11 kwin-wayland",
    "loginctl list-sessions",
    "systemctl list-units --failed",
    "journalctl -b -p err --no-pager -n 25",
    "cat /etc/sddm.conf.d/redro-autologin.conf",
    "ls -l /usr/share/backgrounds/redro",
    "command -v plasma-apply-wallpaperimage",
)


class QMPClient:
    def __init__(self, socket_path: Path, process: subprocess.Popen[bytes], timeout: int = 45):
        self.sock: socket.socket | None = None
        self.reader: Any = None
        self.request_id = 0
        deadline = time.monotonic() + timeout
        last_error: Exception | None = None
        while time.monotonic() < deadline:
            if process.poll() is not None:
                raise RuntimeError(f"QEMU exited before its monitor became ready (exit={process.returncode})")
            try:
                candidate = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
                candidate.settimeout(10)
                candidate.connect(str(socket_path))
                self.sock = candidate
                self.reader = candidate.makefile("rb")
                greeting = self._read_message()
                if "QMP" not in greeting:
                    raise RuntimeError(f"Unexpected QMP greeting: {greeting!r}")
                self.execute("qmp_capabilities")
                return
            except (OSError, RuntimeError, json.JSONDecodeError) as exc:
                last_error = exc
                if self.sock is not None:
                    self.close()
                time.sleep(1)
        raise RuntimeError(f"QEMU monitor did not become ready: {last_error}")

    def _read_message(self) -> dict[str, Any]:
        assert self.reader is not None
        line = self.reader.readline()
        if not line:
            raise RuntimeError("QEMU monitor closed the connection")
        return json.loads(line.decode("utf-8"))

    def execute(self, command: str, arguments: dict[str, Any] | None = None) -> Any:
        assert self.sock is not None
        self.request_id += 1
        request_id = self.request_id
        request: dict[str, Any] = {"execute": command, "id": request_id}
        if arguments is not None:
            request["arguments"] = arguments
        self.sock.sendall(json.dumps(request).encode("utf-8") + b"\r\n")
        while True:
            response = self._read_message()
            if "event" in response:
                continue
            if response.get("id") != request_id:
                continue
            if "error" in response:
                raise RuntimeError(f"QMP {command} failed: {response['error']}")
            return response.get("return")

    def close(self) -> None:
        if self.reader is not None:
            try:
                self.reader.close()
            except OSError:
                pass
            self.reader = None
        if self.sock is not None:
            try:
                self.sock.close()
            except OSError:
                pass
            self.sock = None


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(8 * 1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def normalize_ocr_text(text: str) -> str:
    normalized = re.sub(r"\s+", " ", text.casefold())
    # Tesseract commonly reads the high-contrast GRUB font's "OS" as "0S" or "08".
    return re.sub(r"\b0[8s]\b", "os", normalized)


def has_redro_desktop_marker(text: str) -> bool:
    normalized = normalize_ocr_text(text)
    has_redro_brand = "redro" in normalized and re.search(
        r"(?<![a-z0-9])os(?![a-z0-9])", normalized
    ) is not None
    # The configured wallpaper (redro-core.ks) uniquely includes this tagline;
    # the GRUB entries only contain the product name and must never pass.
    return has_redro_brand and "simple" in normalized and "powerful" in normalized


def has_text_login_prompt(text: str) -> bool:
    """Detect a tty login prompt so a non-graphical boot fails with useful evidence."""
    normalized = normalize_ocr_text(text)
    return re.search(r"\b[\w.-]{1,64}\s+login\s*:", normalized) is not None


def has_password_prompt(text: str) -> bool:
    return re.search(r"\bpassword\s*:", normalize_ocr_text(text)) is not None


def has_live_user_shell_prompt(text: str, username: str) -> bool:
    pattern = re.compile(
        rf"(?<![a-z0-9_.-]){re.escape(username.casefold())}(?:@[\w.-]+)?[^\n]*?(?:\$|#|>)"
    )
    return any(pattern.search(line.casefold()) for line in text.splitlines())


def has_graphical_desktop_marker(text: str) -> bool:
    """Recognize the Redro wallpaper or a visible desktop panel clock/date."""
    if has_redro_desktop_marker(text):
        return True
    normalized = normalize_ocr_text(text)
    clock = re.search(r"\b\d{1,2}:\s?\d{2}\s*(?:am|pm)\b", normalized)
    if clock is None:
        # Tesseract's sparse-text OCR may drop the colon (e.g. `4 26AM`).
        clock = re.search(r"\b\d{3,4}\s*(?:am|pm)\b", normalized)
    date = re.search(r"\b(?:0?[1-9]|1[0-2])/[0-3]?\d/\d{2,4}\b", normalized)
    return clock is not None and date is not None


def has_live_user_identity(text: str, username: str) -> bool:
    """Verify that a read-only `id` probe ran in the intended live-user shell."""
    normalized = normalize_ocr_text(text)
    return re.search(rf"\buid=\d+\({re.escape(username.casefold())}\)", normalized) is not None


def is_redro_boot_menu(text: str) -> bool:
    # BIOS and UEFI use different menu renderers; require distinct menu rows,
    # not a GRUB banner, so a single "Booting Test this media..." line cannot
    # be mistaken for an interactive menu.
    lines = [
        re.sub(r"^[^a-z0-9]+", "", normalize_ocr_text(line).strip())
        for line in text.splitlines()
        if line.strip()
    ]
    has_start_option = any(re.match(r"^start redro os core\b", line) for line in lines)
    has_test_option = any(re.match(r"^test this media\b", line) for line in lines)
    has_troubleshooting = any(re.match(r"^troubleshoot", line) for line in lines)
    # Low-resolution BIOS OCR sometimes misses the longer test-media row.
    # Start + the separate troubleshooting row still identifies the GRUB menu.
    return has_start_option and (has_test_option or has_troubleshooting)


def consume_due_checkpoints(elapsed: float, next_index: int) -> tuple[list[int], int]:
    """Return each newly due checkpoint once and the advanced schedule index."""
    due: list[int] = []
    while next_index < len(BOOT_CHECKPOINT_SECONDS) and elapsed >= BOOT_CHECKPOINT_SECONDS[next_index]:
        due.append(BOOT_CHECKPOINT_SECONDS[next_index])
        next_index += 1
    return due, next_index


def select_default_live_entry(qmp: QMPClient) -> None:
    """Select the first Redro live boot entry from the detected menu."""
    qmp.execute("human-monitor-command", {"command-line": "sendkey home"})
    time.sleep(0.2)
    qmp.execute("human-monitor-command", {"command-line": "sendkey ret"})


def send_key(qmp: QMPClient, key: str) -> None:
    qmp.execute("human-monitor-command", {"command-line": f"sendkey {key} 50"})


def send_console_text(qmp: QMPClient, text: str) -> None:
    """Type a simple lower-case diagnostic command into the active guest TTY."""
    key_names = {
        " ": "spc",
        "-": "minus",
        ".": "dot",
        "/": "slash",
        ";": "semicolon",
    }
    for character in text:
        if character.isascii() and (character.islower() or character.isdigit()):
            key = character
        else:
            key = key_names.get(character)
        if key is None:
            raise ValueError(f"Unsupported console diagnostic character: {character!r}")
        send_key(qmp, key)
        time.sleep(0.12)


def capture_console_text(qmp: QMPClient, tesseract: str, path: Path) -> str:
    # Block-text OCR preserves the Fedora live shell prompt that sparse-text mode drops.
    path.parent.mkdir(parents=True, exist_ok=True)
    qmp.execute("human-monitor-command", {"command-line": f"screendump {path}"})
    if not path.is_file() or path.stat().st_size == 0:
        return ""
    ocr = subprocess.run(
        [tesseract, str(path), "stdout", "--psm", "6"],
        check=True,
        capture_output=True,
        text=True,
        timeout=60,
    )
    text_path = path.with_suffix(".txt")
    text_path.write_text(ocr.stdout, encoding="utf-8")
    return ocr.stdout


def wait_for_console_condition(
    qmp: QMPClient,
    tesseract: str,
    diagnostic_dir: Path,
    screenshot_prefix: str,
    condition: Callable[[str], bool],
    *,
    timeout_seconds: float,
    poll_interval_seconds: float = 1.0,
) -> dict[str, Any]:
    """Poll guest VGA until OCR sees the expected TTY state or the deadline expires."""
    deadline = time.monotonic() + timeout_seconds
    screenshots: list[str] = []
    attempt = 0
    text = ""
    while True:
        screenshot = diagnostic_dir / f"{screenshot_prefix}-{attempt:02d}.ppm"
        text = capture_console_text(qmp, tesseract, screenshot)
        screenshots.append(str(screenshot))
        if condition(text):
            return {"matched": True, "ocr_text": text, "screenshots": screenshots}
        remaining = deadline - time.monotonic()
        if remaining <= 0:
            return {"matched": False, "ocr_text": text, "screenshots": screenshots}
        time.sleep(min(poll_interval_seconds, remaining))
        attempt += 1


def run_console_diagnostic(
    qmp: QMPClient,
    tesseract: str,
    diagnostic_dir: Path,
    index: int,
    command: str,
    screenshot_name: str | None = None,
) -> dict[str, str]:
    """Run one short read-only command on a clean TTY screen and capture it."""
    send_key(qmp, "ctrl+l")
    send_console_text(qmp, command)
    send_key(qmp, "ret")
    time.sleep(CONSOLE_COMMAND_SETTLE_SECONDS)
    basename = screenshot_name or f"command-{index:02d}"
    screenshot = diagnostic_dir / f"{basename}.ppm"
    text = capture_console_text(qmp, tesseract, screenshot)
    return {"command": command, "ocr_text": text, "screenshot": str(screenshot)}


def collect_tty_diagnostics(
    qmp: QMPClient,
    tesseract: str,
    output_dir: Path,
) -> dict[str, Any]:
    """Log into the live TTY and collect read-only desktop/session diagnostics.

    The shell prompt is intentionally not used as the sole login signal: OCR
    frequently misreads the live user's prompt, while the configured MOTD is a
    reliable indication that PAM completed authentication.
    """
    diagnostic_dir = output_dir / "console-diagnostics"
    diagnostic_dir.mkdir(parents=True, exist_ok=True)
    report: dict[str, Any] = {"login_user": "redro", "screenshots": []}

    login_state = wait_for_console_condition(
        qmp,
        tesseract,
        diagnostic_dir,
        "tty-login",
        has_text_login_prompt,
        timeout_seconds=20,
    )
    report["tty_login_prompt_detected"] = login_state["matched"]
    report["tty_login_prompt_ocr"] = login_state["ocr_text"]
    report["screenshots"].extend(login_state["screenshots"])
    if not login_state["matched"]:
        report["shell_prompt_visible"] = False
        return report

    send_console_text(qmp, "redro")
    send_key(qmp, "ret")
    login_state = wait_for_console_condition(
        qmp,
        tesseract,
        diagnostic_dir,
        "login-after-user",
        lambda text: (
            has_password_prompt(text)
            or has_live_user_shell_prompt(text, "redro")
            or "welcome to redro os core" in normalize_ocr_text(text)
        ),
        timeout_seconds=20,
    )
    report["login_ocr"] = login_state["ocr_text"]
    report["screenshots"].extend(login_state["screenshots"])

    if has_password_prompt(login_state["ocr_text"]):
        report["empty_password_prompt_seen"] = True
        send_key(qmp, "ret")  # The live redro account intentionally has an empty password.
        shell_state = wait_for_console_condition(
            qmp,
            tesseract,
            diagnostic_dir,
            "login-after-empty-password",
            lambda text: (
                has_live_user_shell_prompt(text, "redro")
                or "welcome to redro os core" in normalize_ocr_text(text)
            ),
            timeout_seconds=20,
        )
        report["screenshots"].extend(shell_state["screenshots"])
    else:
        shell_state = login_state

    normalized_login = normalize_ocr_text(shell_state["ocr_text"])
    authenticated = (
        shell_state["matched"]
        and (
            has_live_user_shell_prompt(shell_state["ocr_text"], "redro")
            or "welcome to redro os core" in normalized_login
        )
    )
    report["authenticated_live_session"] = bool(authenticated)
    report["shell_prompt_visible"] = bool(authenticated)
    if not authenticated:
        report["post_login_ocr"] = shell_state["ocr_text"]
        return report

    # Run id even if OCR could not recognize the prompt. Its output verifies
    # which account actually reached the shell.
    identity_result = run_console_diagnostic(
        qmp, tesseract, diagnostic_dir, 0, "id", "identity-probe"
    )
    identity_path = diagnostic_dir / "identity-probe.ppm"
    identity_text = identity_result["ocr_text"]
    report["identity_probe_ocr"] = identity_text
    report["identity_probe_screenshot"] = str(identity_path)
    shell_ready = has_live_user_identity(identity_text, report["login_user"])
    report["verified_live_user"] = report["login_user"] if shell_ready else None
    report["identity_probe_passed"] = shell_ready

    results: list[dict[str, str]] = []
    for index, command in enumerate(TTY_DIAGNOSTIC_COMMANDS, start=1):
        results.append(
            run_console_diagnostic(qmp, tesseract, diagnostic_dir, index, command)
        )
    report["commands"] = results
    report["screenshots"].append(identity_result["screenshot"])
    report["screenshots"].extend(item["screenshot"] for item in results)
    return report


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--iso", type=Path, required=True)
    parser.add_argument("--firmware", choices=("bios", "uefi"), required=True)
    parser.add_argument("--output-dir", type=Path, required=True)
    parser.add_argument("--timeout-seconds", type=int, default=1200)
    parser.add_argument("--expected-size", type=int, required=True)
    parser.add_argument("--expected-sha256", required=True)
    parser.add_argument("--ovmf-code", type=Path)
    parser.add_argument("--ovmf-vars", type=Path)
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    output_dir = args.output_dir.resolve()
    output_dir.mkdir(parents=True, exist_ok=True)
    iso = args.iso.resolve(strict=True)
    report_path = output_dir / "result.json"
    screen_path = output_dir / f"{args.firmware}-latest.ppm"
    capture_path = output_dir / f"{args.firmware}-capture.ppm"
    ocr_path = output_dir / f"{args.firmware}-ocr.txt"
    qemu_log = output_dir / f"{args.firmware}-qemu.log"
    serial_log = output_dir / f"{args.firmware}-serial.log"
    qmp_socket = output_dir / "qmp.sock"
    qmp_socket.unlink(missing_ok=True)
    checkpoint_dir = output_dir / "checkpoints"
    checkpoint_dir.mkdir(exist_ok=True)
    next_checkpoint = 0
    checkpoint_records: list[dict[str, Any]] = []

    report: dict[str, Any] = {
        "firmware": args.firmware,
        "iso": str(iso),
        "iso_size_bytes": iso.stat().st_size,
        "iso_sha256": None,
        "guest_hard_disks": 0,
        "guest_network_interfaces": 0,
        "boot_timeout_seconds": args.timeout_seconds,
        "status": "RUNNING",
    }
    process: subprocess.Popen[bytes] | None = None
    qmp: QMPClient | None = None
    started = time.monotonic()
    error: str | None = None
    last_text = ""
    current_stage = "validating ISO"
    boot_menu_detected = False
    boot_enter_sent = False
    tty_probe_sent_at: float | None = None

    try:
        actual_hash = sha256_file(iso)
        report["iso_sha256"] = actual_hash
        if report["iso_size_bytes"] != args.expected_size:
            raise RuntimeError(f"ISO byte size mismatch: expected {args.expected_size}, got {report['iso_size_bytes']}")
        if actual_hash != args.expected_sha256:
            raise RuntimeError(f"ISO SHA-256 mismatch: expected {args.expected_sha256}, got {actual_hash}")
        if "," in str(iso):
            raise RuntimeError("QEMU drive paths containing commas are unsupported by this test")

        qemu = shutil.which("qemu-system-x86_64")
        tesseract = shutil.which("tesseract")
        if not qemu or not tesseract:
            raise RuntimeError("Required executables not found: qemu-system-x86_64 and tesseract")

        machine = "q35" if args.firmware == "uefi" else "pc"
        command = [
            qemu,
            "-machine", f"{machine},accel=tcg",
            "-cpu", "max",
            "-smp", "2",
            "-m", "6144",
            "-vga", "std",
            "-display", "vnc=127.0.0.1:0",
            "-drive", f"file={iso},media=cdrom,format=raw,readonly=on",
            "-boot", "order=d,menu=off",
            "-nic", "none",
            "-serial", f"file:{serial_log}",
            "-qmp", f"unix:{qmp_socket},server=on,wait=off",
            "-monitor", "none",
            "-no-reboot",
            "-no-shutdown",
        ]

        if args.firmware == "uefi":
            if not args.ovmf_code or not args.ovmf_vars:
                raise RuntimeError("UEFI mode requires --ovmf-code and --ovmf-vars")
            code = args.ovmf_code.resolve(strict=True)
            vars_source = args.ovmf_vars.resolve(strict=True)
            vars_copy = output_dir / "OVMF_VARS-disposable.fd"
            shutil.copyfile(vars_source, vars_copy)
            command.extend([
                "-drive", f"if=pflash,format=raw,readonly=on,file={code}",
                "-drive", f"if=pflash,format=raw,file={vars_copy}",
            ])
            report["ovmf_code"] = str(code)
            report["disposable_ovmf_vars"] = str(vars_copy)

        report["qemu_command"] = command
        print(f"Starting {args.firmware.upper()} QEMU smoke test; guest has no hard disk or network.", flush=True)
        with qemu_log.open("wb") as log_stream:
            process = subprocess.Popen(
                command,
                stdin=subprocess.DEVNULL,
                stdout=log_stream,
                stderr=subprocess.STDOUT,
                start_new_session=True,
            )
            qmp = QMPClient(qmp_socket, process)
            deadline = time.monotonic() + args.timeout_seconds
            current_stage = "waiting for Redro desktop"
            while time.monotonic() < deadline:
                if process.poll() is not None:
                    raise RuntimeError(
                        f"QEMU exited during {current_stage} before desktop detection "
                        f"(exit={process.returncode})"
                    )
                capture_path.unlink(missing_ok=True)
                hmp_command = f"screendump {capture_path}"
                qmp.execute("human-monitor-command", {"command-line": hmp_command})
                if capture_path.is_file() and capture_path.stat().st_size > 0:
                    capture_path.replace(screen_path)
                    ocr = subprocess.run(
                        [tesseract, str(screen_path), "stdout", "--psm", "11"],
                        check=True,
                        capture_output=True,
                        text=True,
                        timeout=60,
                    )
                    last_text = ocr.stdout
                    ocr_path.write_text(last_text, encoding="utf-8")
                    if is_redro_boot_menu(last_text) and not boot_enter_sent:
                        current_stage = "selecting first Redro boot entry"
                        menu_path = output_dir / f"{args.firmware}-boot-menu.ppm"
                        screen_path.replace(menu_path)
                        report["boot_menu_screenshot"] = str(menu_path)
                        select_default_live_entry(qmp)
                        boot_enter_sent = True
                        boot_menu_detected = True
                        current_stage = "booting first Redro live entry"
                        print("Detected Redro boot menu; sent Home then Enter to start the first live entry.", flush=True)
                    elapsed = time.monotonic() - started
                    due_checkpoints, next_checkpoint = consume_due_checkpoints(elapsed, next_checkpoint)
                    for checkpoint_second in due_checkpoints:
                        checkpoint_source = screen_path
                        if not checkpoint_source.is_file():
                            checkpoint_source = output_dir / f"{args.firmware}-boot-menu.ppm"
                        if checkpoint_source.is_file():
                            checkpoint_image = checkpoint_dir / f"{args.firmware}-{checkpoint_second:04d}s.ppm"
                            checkpoint_ocr = checkpoint_dir / f"{args.firmware}-{checkpoint_second:04d}s-ocr.txt"
                            shutil.copyfile(checkpoint_source, checkpoint_image)
                            checkpoint_ocr.write_text(last_text, encoding="utf-8")
                            checkpoint_records.append({
                                "scheduled_seconds": checkpoint_second,
                                "elapsed_seconds": round(elapsed, 1),
                                "stage": current_stage,
                                "screenshot": str(checkpoint_image),
                                "ocr_text": str(checkpoint_ocr),
                            })
                            print(
                                f"Saved {args.firmware.upper()} boot checkpoint at "
                                f"{elapsed:.1f}s ({current_stage}).",
                                flush=True,
                            )
                    if has_graphical_desktop_marker(last_text):
                        desktop_path = output_dir / f"{args.firmware}-desktop.ppm"
                        screen_path.replace(desktop_path)
                        current_stage = "KDE graphical desktop detected"
                        redro_wallpaper_detected = has_redro_desktop_marker(last_text)
                        report.update({
                            "status": "PASS",
                            "desktop_marker": (
                                "Configured Redro wallpaper slogan detected by OCR in the guest VGA screenshot"
                                if redro_wallpaper_detected
                                else "KDE panel clock and date detected by OCR in the guest VGA screenshot"
                            ),
                            "redro_wallpaper_detected": redro_wallpaper_detected,
                            "screenshot": str(desktop_path),
                            "ocr_text": last_text,
                            "elapsed_seconds": round(time.monotonic() - started, 1),
                            "qemu_exit_code_at_capture": process.poll(),
                            "boot_menu_detected": boot_menu_detected,
                            "boot_selection_home_enter_sent": boot_enter_sent,
                        })
                        print(
                            f"PASS: KDE graphical desktop detected in {args.firmware.upper()} mode "
                            f"(Redro wallpaper {'present' if redro_wallpaper_detected else 'not detected'}).",
                            flush=True,
                        )
                        send_key(qmp, "ctrl-alt-f2")
                        report["post_desktop_tty_probe_sent"] = True
                        try:
                            report["console_diagnostics"] = collect_tty_diagnostics(qmp, tesseract, output_dir)
                        except Exception as diagnostic_error:
                            report["console_diagnostics_error"] = (
                                f"{type(diagnostic_error).__name__}: {diagnostic_error}"
                            )
                        break
                    if has_text_login_prompt(last_text):
                        current_stage = "text login prompt (graphical desktop did not start)"
                        report["text_login_prompt_detected"] = True
                        report["console_diagnostics"] = collect_tty_diagnostics(qmp, tesseract, output_dir)
                        raise RuntimeError(
                            "Guest reached a text login prompt instead of the Redro desktop; "
                            f"OCR: {last_text[:600]!r}; read-only console diagnostics were attempted"
                        )
                    if elapsed >= 300 and tty_probe_sent_at is None:
                        current_stage = "probing tty2 after non-desktop boot"
                        send_key(qmp, "ctrl-alt-f2")
                        tty_probe_sent_at = time.monotonic()
                        report["tty_probe_sent"] = True
                        report["tty_probe_elapsed_seconds"] = round(elapsed, 1)
                        print("No Redro desktop after 300 seconds; sent Ctrl+Alt+F2 to probe the guest TTY.", flush=True)
                    elif tty_probe_sent_at is not None and time.monotonic() - tty_probe_sent_at >= 25:
                        current_stage = "no visible TTY after Ctrl+Alt+F2 probe"
                        raise RuntimeError(
                            "No Redro desktop was detected, and the VGA screen remained unreadable "
                            "for 25 seconds after the tty2 probe; last OCR text: "
                            f"{last_text[:600]!r}"
                        )
                elapsed = time.monotonic() - started
                sample_interval = 3 if elapsed < 90 and not boot_enter_sent else 10
                time.sleep(min(sample_interval, max(1, deadline - time.monotonic())))
            else:
                raise RuntimeError(
                    f"Timed out after {args.timeout_seconds}s during {current_stage} without OCR detection "
                    f"of the configured Redro wallpaper; "
                    f"last OCR text: {last_text[:1200]!r}"
                )
    except Exception as exc:  # Report diagnostics before returning failure to Actions.
        error = f"{type(exc).__name__}: {exc}"
        report.update({
            "status": "FAIL",
            "error": error,
            "elapsed_seconds": round(time.monotonic() - started, 1),
        })
        print(f"FAIL: {error}", file=sys.stderr, flush=True)
    finally:
        if qmp is not None:
            qmp.close()
        if process is not None and process.poll() is None:
            process.terminate()
            try:
                process.wait(timeout=15)
            except subprocess.TimeoutExpired:
                process.kill()
                process.wait(timeout=10)
        report["qemu_exit_code"] = process.returncode if process is not None else None
        report["elapsed_seconds"] = round(time.monotonic() - started, 1)
        report["last_stage"] = current_stage
        report["boot_menu_detected"] = boot_menu_detected
        report["boot_selection_home_enter_sent"] = boot_enter_sent
        report["tty_probe_sent"] = tty_probe_sent_at is not None
        report["tty_probe_elapsed_seconds"] = report.get("tty_probe_elapsed_seconds")
        report["last_ocr_text"] = last_text
        report["checkpoint_screenshots"] = checkpoint_records
        report["serial_log"] = str(serial_log)
        report["serial_log_bytes"] = serial_log.stat().st_size if serial_log.exists() else 0
        if screen_path.is_file():
            report["last_screenshot"] = str(screen_path)
        report_path.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    return 0 if report.get("status") == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
