#!/usr/bin/env python3
"""Regression tests for the Core QEMU desktop and GRUB OCR markers."""

from __future__ import annotations

import importlib.util
import sys
import unittest
from pathlib import Path
from unittest.mock import patch


SCRIPT = Path(__file__).resolve().parents[1] / "qemu-live-boot-smoke.py"
SPEC = importlib.util.spec_from_file_location("qemu_live_boot_smoke", SCRIPT)
assert SPEC is not None and SPEC.loader is not None
QEMU_TEST = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(QEMU_TEST)


class ExplicitArtifactIdentityTests(unittest.TestCase):
    def test_qemu_runner_requires_explicit_size_and_checksum(self) -> None:
        with patch.object(
            sys,
            "argv",
            ["qemu-live-boot-smoke.py", "--iso", "candidate.iso", "--firmware", "bios", "--output-dir", "out"],
        ):
            with self.assertRaises(SystemExit) as raised:
                QEMU_TEST.parse_args()
        self.assertEqual(raised.exception.code, 2)

    def test_qemu_runner_accepts_explicit_final_artifact_identity(self) -> None:
        with patch.object(
            sys,
            "argv",
            [
                "qemu-live-boot-smoke.py",
                "--iso", "candidate.iso",
                "--firmware", "bios",
                "--output-dir", "out",
                "--expected-size", "123456",
                "--expected-sha256", "a" * 64,
            ],
        ):
            args = QEMU_TEST.parse_args()
        self.assertEqual(args.expected_size, 123456)
        self.assertEqual(args.expected_sha256, "a" * 64)


class DesktopMarkerTests(unittest.TestCase):
    def test_custom_wallpaper_brand_and_tagline_pass(self) -> None:
        self.assertTrue(
            QEMU_TEST.has_redro_desktop_marker(
                "Redro OS — Simple · Fast · Powerful"
            )
        )

    def test_uefi_grub_menu_does_not_pass_as_desktop(self) -> None:
        grub = """GRUB version 2.12
        Start Redro OS Core 45
        Test this media & start Redro OS Core 45
        Troubleshooting -->"""
        self.assertFalse(QEMU_TEST.has_redro_desktop_marker(grub))

    def test_bios_boot_message_does_not_pass_as_desktop(self) -> None:
        self.assertFalse(
            QEMU_TEST.has_redro_desktop_marker(
                "Booting 'Test this media & start Redro OS Core 45'"
            )
        )

    def test_partial_brand_or_tagline_does_not_pass(self) -> None:
        self.assertFalse(
            QEMU_TEST.has_redro_desktop_marker("Redro OS simple fast")
        )

    def test_kde_panel_clock_and_date_pass_without_redro_wallpaper(self) -> None:
        # OCR captured the panel time as `426AM` (colon omitted) in Run #49.
        self.assertTrue(QEMU_TEST.has_graphical_desktop_marker("A 426AM Q\n12/16/26"))
        self.assertFalse(QEMU_TEST.has_redro_desktop_marker("A 426AM Q\n12/16/26"))

    def test_kde_panel_clock_and_date_with_colon_are_detected(self) -> None:
        self.assertTrue(QEMU_TEST.has_graphical_desktop_marker("4:26 AM\n12/16/2026"))

    def test_clock_without_date_does_not_pass_as_desktop(self) -> None:
        self.assertFalse(QEMU_TEST.has_graphical_desktop_marker("4:26 AM"))

    def test_fedora_tty_login_is_detected_as_non_graphical_failure(self) -> None:
        self.assertTrue(QEMU_TEST.has_text_login_prompt("Redro OS Core\n fedora login:"))

    def test_generic_tty_hostname_login_is_detected(self) -> None:
        self.assertTrue(QEMU_TEST.has_text_login_prompt("localhost login:"))

    def test_unrelated_screen_is_not_a_tty_login_prompt(self) -> None:
        self.assertFalse(QEMU_TEST.has_text_login_prompt("Welcome to Redro OS Core"))

    def test_live_identity_requires_id_uid_output(self) -> None:
        self.assertTrue(
            QEMU_TEST.has_live_user_identity(
                "uid=1000(redro) gid=1000(redro) groups=1000(redro),10(wheel)",
                "redro",
            )
        )
        self.assertFalse(
            QEMU_TEST.has_live_user_identity(
                "fedora login: redro\nWelcome to Redro OS Core.", "redro"
            )
        )
        self.assertFalse(
            QEMU_TEST.has_live_user_identity("uid=1000(fedora) gid=1000(fedora)", "redro")
        )

    def test_uefi_menu_is_detected_for_enter_key(self) -> None:
        grub = """GRUB version 2.12
        Start Redro 0S Core 45
        Test this media & start Redro OS Core 45
        Troubleshooting -->"""
        self.assertTrue(QEMU_TEST.is_redro_boot_menu(grub))

    def test_bios_menu_is_detected_without_grub_banner(self) -> None:
        menu = """ > Start Redro OS Core 45
        * Test this media & start Redro OS Core 45
        Troubleshooting -->"""
        self.assertTrue(QEMU_TEST.is_redro_boot_menu(menu))

    def test_bios_menu_is_detected_when_test_row_is_missed_by_ocr(self) -> None:
        menu = """ > Start Redro 0S Core 45
        Troubleshooting -->"""
        self.assertTrue(QEMU_TEST.is_redro_boot_menu(menu))

    def test_actual_bios_ocr_with_os_misread_as_zero_eight_is_detected(self) -> None:
        menu = """GRUB version 2.12
        Start Redro 08 Core 45
        *Test this media & start Redro OS Core 45
        Troubleshooting -->"""
        self.assertTrue(QEMU_TEST.is_redro_boot_menu(menu))

    def test_bios_booting_line_is_not_a_menu(self) -> None:
        self.assertFalse(
            QEMU_TEST.is_redro_boot_menu(
                "Booting 'Test this media & start Redro OS Core 45'"
            )
        )

    def test_password_prompt_is_detected(self) -> None:
        self.assertTrue(QEMU_TEST.has_password_prompt("Password:"))
        self.assertFalse(QEMU_TEST.has_password_prompt("fedora login:"))

    def test_live_user_shell_prompt_requires_expected_user_and_prompt_marker(self) -> None:
        self.assertTrue(
            QEMU_TEST.has_live_user_shell_prompt("[redro@localhost-live ~]$", "redro")
        )
        self.assertFalse(
            QEMU_TEST.has_live_user_shell_prompt("fedora login: redro", "redro")
        )
        self.assertFalse(
            QEMU_TEST.has_live_user_shell_prompt("[fedora@localhost-live ~]$", "redro")
        )

    def test_live_user_shell_prompt_accepts_tesseract_block_ocr_of_fedora_prompt(self) -> None:
        self.assertTrue(
            QEMU_TEST.has_live_user_shell_prompt("(redrogfedora ~]$ Bl", "redro")
        )

    def test_grub_selection_moves_to_first_entry_then_enters(self) -> None:
        class FakeQMP:
            def __init__(self) -> None:
                self.commands: list[str] = []

            def execute(self, _command: str, arguments: dict[str, str]) -> None:
                self.commands.append(arguments["command-line"])

        fake_qmp = FakeQMP()
        with patch.object(QEMU_TEST.time, "sleep") as sleep:
            QEMU_TEST.select_default_live_entry(fake_qmp)

        self.assertEqual(fake_qmp.commands, ["sendkey home", "sendkey ret"])
        sleep.assert_called_once_with(0.2)


class CheckpointScheduleTests(unittest.TestCase):
    def test_checkpoint_frames_are_ordered_and_precede_timeout(self) -> None:
        checkpoints = QEMU_TEST.BOOT_CHECKPOINT_SECONDS
        self.assertEqual(checkpoints, tuple(sorted(set(checkpoints))))
        self.assertTrue(checkpoints)
        self.assertLess(checkpoints[-1], 600)

    def test_due_checkpoints_are_consumed_exactly_once(self) -> None:
        due, index = QEMU_TEST.consume_due_checkpoints(17.0, 0)
        self.assertEqual(due, [15])
        self.assertEqual(index, 1)

        # Repeating the same elapsed-time poll must not keep saving checkpoint 15.
        due, index = QEMU_TEST.consume_due_checkpoints(17.0, index)
        self.assertEqual(due, [])
        self.assertEqual(index, 1)

        due, index = QEMU_TEST.consume_due_checkpoints(181.0, index)
        self.assertEqual(due, [60, 180])
        self.assertEqual(index, 3)


class ConsoleDiagnosticInputTests(unittest.TestCase):
    class FakeQMP:
        def __init__(self) -> None:
            self.commands: list[str] = []

        def execute(self, _command: str, arguments: dict[str, str]) -> None:
            self.commands.append(arguments["command-line"])

    def test_tty_probe_switches_to_virtual_console_two(self) -> None:
        fake_qmp = self.FakeQMP()
        QEMU_TEST.send_key(fake_qmp, "ctrl-alt-f2")
        self.assertEqual(fake_qmp.commands, ["sendkey ctrl-alt-f2 50"])

    def test_console_command_maps_spaces_dashes_slashes_and_semicolons(self) -> None:
        fake_qmp = self.FakeQMP()
        with patch.object(QEMU_TEST.time, "sleep"):
            QEMU_TEST.send_console_text(fake_qmp, "a -b/c;1")
        self.assertEqual(
            fake_qmp.commands,
            [
                "sendkey a 50",
                "sendkey spc 50",
                "sendkey minus 50",
                "sendkey b 50",
                "sendkey slash 50",
                "sendkey c 50",
                "sendkey semicolon 50",
                "sendkey 1 50",
            ],
        )

    def test_console_command_rejects_unsupported_characters(self) -> None:
        fake_qmp = self.FakeQMP()
        with self.assertRaises(ValueError):
            QEMU_TEST.send_console_text(fake_qmp, "bad command!\n")

    def test_runtime_diagnostic_commands_use_supported_console_keys(self) -> None:
        fake_qmp = self.FakeQMP()
        commands = [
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
        ]
        with patch.object(QEMU_TEST.time, "sleep"):
            for command in commands:
                QEMU_TEST.send_console_text(fake_qmp, command)

        self.assertGreater(len(fake_qmp.commands), 0)

    def test_diagnostic_command_clears_screen_and_captures_one_command(self) -> None:
        fake_qmp = self.FakeQMP()
        diagnostic_dir = Path("/tmp/redro-test-diagnostics")
        with (
            patch.object(QEMU_TEST.time, "sleep") as sleep,
            patch.object(QEMU_TEST, "send_console_text") as send_text,
            patch.object(QEMU_TEST, "capture_console_text", return_value="active") as capture,
        ):
            result = QEMU_TEST.run_console_diagnostic(
                fake_qmp,
                "tesseract",
                diagnostic_dir,
                2,
                "sudo -n systemctl is-active sddm",
            )

        self.assertEqual(fake_qmp.commands, ["sendkey ctrl+l 50", "sendkey ret 50"])
        send_text.assert_called_once_with(fake_qmp, "sudo -n systemctl is-active sddm")
        capture.assert_called_once_with(
            fake_qmp,
            "tesseract",
            diagnostic_dir / "command-02.ppm",
        )
        sleep.assert_called_once_with(QEMU_TEST.CONSOLE_COMMAND_SETTLE_SECONDS)
        self.assertEqual(result["ocr_text"], "active")

    def test_tty_diagnostics_use_motd_when_ocr_misreads_shell_prompt(self) -> None:
        fake_qmp = self.FakeQMP()
        states = [
            {"matched": True, "ocr_text": "fedora login:", "screenshots": []},
            {
                "matched": True,
                "ocr_text": "Welcome to Redro OS Core.\\n[redro@fedora ~]$",
                "screenshots": [],
            },
        ]
        diagnostic_results = [
            {"command": "id", "ocr_text": "uid=1000(redro) gid=1000(redro)", "screenshot": "id.png"}
        ]
        diagnostic_results.extend(
            {"command": f"probe-{index}", "ocr_text": "ok", "screenshot": f"{index}.png"}
            for index in range(len(QEMU_TEST.TTY_DIAGNOSTIC_COMMANDS))
        )
        with (
            patch.object(QEMU_TEST, "wait_for_console_condition", side_effect=states),
            patch.object(QEMU_TEST, "send_console_text") as send_text,
            patch.object(QEMU_TEST, "run_console_diagnostic", side_effect=diagnostic_results) as run_diagnostic,
        ):
            report = QEMU_TEST.collect_tty_diagnostics(
                fake_qmp, "tesseract", Path("/tmp/redro-test-diagnostics")
            )

        self.assertTrue(report["authenticated_live_session"])
        self.assertTrue(report["identity_probe_passed"])
        self.assertEqual(report["verified_live_user"], "redro")
        self.assertEqual(
            run_diagnostic.call_count, 1 + len(QEMU_TEST.TTY_DIAGNOSTIC_COMMANDS)
        )
        send_text.assert_called_once_with(fake_qmp, "redro")

    def test_tty_diagnostics_do_not_type_username_before_login_prompt(self) -> None:
        fake_qmp = self.FakeQMP()
        state = {"matched": False, "ocr_text": "KDE desktop", "screenshots": []}
        with (
            patch.object(QEMU_TEST, "wait_for_console_condition", return_value=state),
            patch.object(QEMU_TEST, "send_console_text") as send_text,
            patch.object(QEMU_TEST, "run_console_diagnostic") as run_diagnostic,
        ):
            report = QEMU_TEST.collect_tty_diagnostics(
                fake_qmp, "tesseract", Path("/tmp/redro-test-diagnostics")
            )

        self.assertFalse(report["tty_login_prompt_detected"])
        self.assertFalse(report["shell_prompt_visible"])
        send_text.assert_not_called()
        run_diagnostic.assert_not_called()

    def test_tty_diagnostics_do_not_run_commands_before_shell_prompt(self) -> None:
        fake_qmp = self.FakeQMP()
        states = [
            {"matched": True, "ocr_text": "fedora login:", "screenshots": []},
            {"matched": False, "ocr_text": "fedora login:", "screenshots": []},
        ]
        with (
            patch.object(QEMU_TEST, "wait_for_console_condition", side_effect=states),
            patch.object(QEMU_TEST, "send_console_text") as send_text,
            patch.object(QEMU_TEST, "run_console_diagnostic") as run_diagnostic,
        ):
            report = QEMU_TEST.collect_tty_diagnostics(
                fake_qmp, "tesseract", Path("/tmp/redro-test-diagnostics")
            )

        self.assertTrue(report["tty_login_prompt_detected"])
        self.assertFalse(report["shell_prompt_visible"])
        send_text.assert_called_once_with(fake_qmp, "redro")
        self.assertEqual(fake_qmp.commands, ["sendkey ret 50"])
        run_diagnostic.assert_not_called()

    def test_tty_diagnostics_submit_empty_password_only_after_password_prompt(self) -> None:
        fake_qmp = self.FakeQMP()
        states = [
            {"matched": True, "ocr_text": "fedora login:", "screenshots": []},
            {"matched": True, "ocr_text": "Password:", "screenshots": []},
            {"matched": False, "ocr_text": "fedora login:", "screenshots": []},
        ]
        with (
            patch.object(QEMU_TEST, "wait_for_console_condition", side_effect=states),
            patch.object(QEMU_TEST, "send_console_text") as send_text,
            patch.object(QEMU_TEST, "run_console_diagnostic") as run_diagnostic,
        ):
            report = QEMU_TEST.collect_tty_diagnostics(
                fake_qmp, "tesseract", Path("/tmp/redro-test-diagnostics")
            )

        self.assertTrue(report["empty_password_prompt_seen"])
        self.assertFalse(report["shell_prompt_visible"])
        send_text.assert_called_once_with(fake_qmp, "redro")
        self.assertEqual(fake_qmp.commands, ["sendkey ret 50", "sendkey ret 50"])
        run_diagnostic.assert_not_called()


if __name__ == "__main__":
    unittest.main(verbosity=2)
