"""Exercise installation and power through their public commands, in isolation."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

REPO = Path(__file__).resolve().parents[1]


class DotfilesTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="dotfiles-test-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.user_dir = self.root / "user"
        self.config = self.root / "config"
        self.state = self.root / "state"
        self.runtime = self.root / "runtime"
        self.mock_bin = self.root / "bin"
        for directory in (self.user_dir, self.config, self.state, self.runtime, self.mock_bin):
            directory.mkdir()
        self.env = dict(os.environ, HOME=str(self.user_dir),
                        XDG_CONFIG_HOME=str(self.config), XDG_STATE_HOME=str(self.state),
                        XDG_RUNTIME_DIR=str(self.runtime), DOTFILES_HOST="home-hp-victus",
                        DOTFILES_SYS_ROOT=str(self.root / "sys"))
        self.env["PATH"] = str(self.mock_bin) + os.pathsep + os.environ["PATH"]
        self.mock("notify-send", "exit 0")
        self.backend_state = self.root / "profile"
        self.backend_state.write_text("balanced\n")
        self.env["TEST_PROFILE"] = str(self.backend_state)
        self.mock("powerprofilesctl", '''
case "$1" in
    get) cat "$TEST_PROFILE" ;;
    set)
        [ "${TEST_POWER_FAILURE:-}" != reject ] || exit 1
        [ "${TEST_POWER_FAILURE:-}" != ignore ] || exit 0
        printf '%s\\n' "$2" >"$TEST_PROFILE"
        ;;
esac
''')

    def mock(self, name, body):
        path = self.mock_bin / name
        path.write_text("#!/usr/bin/env bash\n" + body + "\n")
        path.chmod(0o755)

    def run_command(self, *args, success=True):
        result = subprocess.run([str(REPO / args[0]), *args[1:]], env=self.env,
                                cwd=REPO, text=True, capture_output=True)
        if success:
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        else:
            self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
        return result

    def saver_status(self):
        return json.loads(self.run_command("scripts/battery-saver", "status").stdout)

    def run_tui(self, answers):
        result = subprocess.run([str(REPO / "install.sh"), "--tui", "--plain", "--dry-run"],
                                env=self.env, cwd=REPO, text=True, capture_output=True,
                                input=answers)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        return [line.strip() for line in result.stdout.splitlines() if line.strip()]

    def test_tui_dry_run_plans_steps_in_install_order(self):
        # host: home-hp-victus (2); steps: dev, links, packages; categories: core dev
        plan = self.run_tui("2\n5 4 1\n1 3\n")
        self.assertEqual(plan, [
            f"{REPO}/scripts/host-id --pin home-hp-victus",
            f"{REPO}/install.sh --packages core dev",
            f"{REPO}/install.sh --link",
            f"{REPO}/install.sh --dev",
        ])
        self.assertFalse((self.config / "dotfiles-host").exists())

    def test_tui_defaults_link_with_auto_host(self):
        self.assertEqual(self.run_tui("\n\n"), [f"{REPO}/install.sh --link"])

    def test_install_theme_and_reinstall_leave_checkout_unchanged(self):
        before = subprocess.check_output(["git", "diff", "--binary"], cwd=REPO)
        self.run_command("install.sh", "--link")
        self.assertFalse((self.config / "hypr").is_symlink())
        self.assertTrue((self.config / "hypr/hyprland.lua").is_symlink())
        self.assertEqual((self.config / "kanshi/config").resolve(),
                         REPO / "hosts/home-hp-victus/kanshi")
        for theme in ("light", "dark", "toggle"):
            self.run_command("scripts/theme-switcher.sh", theme, "--no-reload")
        self.assertEqual((self.state / "dotfiles/theme/current").read_text(), "light\n")
        self.assertEqual((self.config / "kitty/current-theme.conf").read_bytes(),
                         (REPO / ".config/kitty/themes/rumda-light.conf").read_bytes())
        local = self.config / "hypr/monitors.lua"
        local.write_text("-- local override\n")
        self.run_command("install.sh", "--link")
        self.assertEqual(local.read_text(), "-- local override\n")
        self.assertEqual(subprocess.check_output(["git", "diff", "--binary"], cwd=REPO), before)

    def test_migrate_directory_links_and_preserve_btop_preferences(self):
        (self.config / "kitty").symlink_to(REPO / ".config/kitty")
        self.run_command("install.sh", "--link")
        self.assertFalse((self.config / "kitty").is_symlink())
        self.assertTrue(list(self.user_dir.glob(".config_backup_*/**/kitty")))
        btop = self.config / "btop/btop.conf"
        with btop.open("a") as stream:
            stream.write("\n# local preference\n")
        self.run_command("scripts/theme-switcher.sh", "light", "--no-reload")
        self.assertIn("# local preference", btop.read_text())
        self.assertIn('color_theme = "rainy-light"', btop.read_text())

    def test_migration_preserves_machine_local_files(self):
        old = self.root / "old-hypr"
        old.mkdir()
        (old / "monitors.lua").write_text("-- private local override\n")
        (self.config / "hypr").symlink_to(old)
        self.run_command("install.sh", "--link")
        self.assertEqual((self.config / "hypr/monitors.lua").read_text(), "-- private local override\n")
        self.assertEqual((old / "monitors.lua").read_text(), "-- private local override\n")

    def test_jsonc_preserves_comment_markers_inside_strings(self):
        import importlib.util
        spec = importlib.util.spec_from_file_location("config_check", REPO / "lib/config_check.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        path = self.root / "example.jsonc"
        path.write_text('{/* comment */"url":"https://example.test/a,}", // comment\n"items":[1,],}')
        self.assertEqual(module.load_jsonc(path), {"url": "https://example.test/a,}", "items": [1]})

    def test_legacy_theme_selection_is_migrated(self):
        (self.config / "current_theme").write_text("light\n")
        self.run_command("install.sh", "--link")
        self.assertEqual((self.state / "dotfiles/theme/current").read_text(), "light\n")

    def test_failed_profile_restores_policy_and_reports_backend(self):
        self.env["TEST_POWER_FAILURE"] = "reject"
        self.run_command("scripts/powerctl", "power-saver", success=False)
        self.assertEqual((self.runtime / "battery-saver.mode").read_text(), "auto\n")
        self.assertIn("normal", self.saver_status()["class"])
        self.assertFalse((self.runtime / "battery-saver.applied").exists())

    def test_unconfirmed_profile_fails(self):
        self.env["TEST_POWER_FAILURE"] = "ignore"
        self.run_command("scripts/powerctl", "performance", success=False)
        self.assertEqual(self.run_command("scripts/powerctl", "status").stdout, "balanced\n")

    def test_external_changes_are_visible_and_manual_policy_survives(self):
        self.run_command("scripts/powerctl", "performance")
        self.assertEqual((self.runtime / "battery-saver.mode").read_text(), "performance\n")
        self.backend_state.write_text("power-saver\n")
        self.assertIn("saver", self.saver_status()["class"])
        self.run_command("scripts/battery-saver", "on")
        self.assertEqual(self.backend_state.read_text(), "power-saver\n")

    def test_automatic_policy_follows_ac(self):
        mains = self.root / "sys/class/power_supply/AC"
        mains.mkdir(parents=True)
        (mains / "type").write_text("Mains\n")
        (mains / "online").write_text("1\n")
        self.run_command("scripts/battery-saver", "auto")
        self.assertEqual(self.backend_state.read_text(), "balanced\n")
        (mains / "online").write_text("0\n")
        self.run_command("scripts/battery-saver", "auto")
        self.assertEqual(self.backend_state.read_text(), "power-saver\n")

    def test_panel_refresh_follows_saver(self):
        mains = self.root / "sys/class/power_supply/AC"
        mains.mkdir(parents=True)
        (mains / "type").write_text("Mains\n")
        (mains / "online").write_text("0\n")
        source = self.config / "kanshi/config"
        source.parent.mkdir()
        source.write_text('profile desk {\n'
                          '    output "HDMI-A-1" enable mode 1920x1080@144Hz\n'
                          '    output "eDP-1" enable mode 1920x1080@144Hz position 1920,0\n'
                          '}\n')
        # Never reach the real session's kanshi.
        for name in ("pgrep", "pkill", "kanshictl"):
            self.mock(name, "exit 1")
        self.mock("kanshi", "exit 0")
        runtime = self.runtime / "kanshi.config"
        self.run_command("scripts/battery-saver", "auto")
        self.assertIn('"eDP-1" enable mode 1920x1080@60Hz position', runtime.read_text())
        self.assertIn('"HDMI-A-1" enable mode 1920x1080@144Hz', runtime.read_text())
        (mains / "online").write_text("1\n")
        self.run_command("scripts/battery-saver", "auto")
        self.assertEqual(runtime.read_text(), source.read_text())

    def test_platform_profile_adapter(self):
        # Give the subprocess core utilities without powerprofilesctl.
        import shutil
        restricted = self.root / "restricted-bin"
        restricted.mkdir()
        for command in ("bash", "readlink", "dirname", "mkdir", "cat", "rm", "flock"):
            (restricted / command).symlink_to(shutil.which(command))
        self.env["PATH"] = str(restricted)
        profile = self.root / "sys/firmware/acpi/platform_profile"
        profile.parent.mkdir(parents=True)
        profile.write_text("balanced\n")
        self.run_command("scripts/powerctl", "power-saver")
        self.assertEqual(profile.read_text(), "low-power\n")
        self.assertEqual(self.run_command("scripts/powerctl", "status").stdout, "power-saver\n")

    def mock_system(self, display_manager, shell):
        calls = self.root / "sudo-calls"
        calls.touch()
        self.env.update(USER="tester", TEST_CALLS=str(calls), TEST_DM=display_manager)
        self.mock("sudo", 'printf "%s\\n" "$*" >>"$TEST_CALLS"')
        self.mock("systemctl", '[ "$2" != display-manager.service ] || [ "$TEST_DM" = yes ]')
        self.mock("getent", f'echo "tester:x:1000:1000::/home/tester:{shell}"')
        self.mock("id", "echo tester docker")
        return calls

    def test_services_enable_sddm_only_without_a_display_manager(self):
        calls = self.mock_system("no", "/usr/bin/zsh")
        self.run_command("install.sh", "--services")
        self.assertIn("systemctl enable sddm.service\n", calls.read_text())
        self.assertNotIn("usermod", calls.read_text())
        calls.write_text("")
        self.env["TEST_DM"] = "yes"
        self.run_command("install.sh", "--services")
        self.assertNotIn("sddm", calls.read_text())

    def test_zsh_becomes_login_shell_once(self):
        # Pre-create the checkouts so nothing is cloned.
        for name in ("zsh-autosuggestions", "zsh-syntax-highlighting"):
            (self.user_dir / ".oh-my-zsh/custom/plugins" / name).mkdir(parents=True)
        self.env.pop("ZSH_CUSTOM", None)
        calls = self.mock_system("no", "/usr/bin/fish")
        self.run_command("install.sh", "--zsh")
        self.assertEqual(calls.read_text(), "chsh -s /usr/bin/zsh tester\n")
        calls.write_text("")
        self.mock_system("no", "/usr/bin/zsh")
        self.run_command("install.sh", "--zsh")
        self.assertEqual(calls.read_text(), "")

    def test_invalid_host_never_creates_a_pointer(self):
        self.run_command("scripts/host-id", "--pin", "../outside", success=False)
        self.assertFalse((self.config / "dotfiles-host").exists())


if __name__ == "__main__":
    unittest.main()
