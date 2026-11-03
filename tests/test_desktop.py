"""Regression checks for desktop helpers using isolated command adapters."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

REPO = Path(__file__).resolve().parents[1]


class DesktopTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.env = dict(os.environ, PATH=str(self.root) + os.pathsep + os.environ['PATH'],
                        XDG_RUNTIME_DIR=str(self.root), TEST_ROOT=str(self.root))
        self.mock('notify-send', 'printf "%s\\n" "$*" >> "$TEST_ROOT/notifications"')

    def mock(self, name, body):
        path = self.root / name
        path.write_text('#!/usr/bin/env bash\n' + body + '\n')
        path.chmod(0o755)

    def run_script(self, name, *args):
        return subprocess.run([str(REPO / 'scripts' / name), *args],
                              env=self.env, capture_output=True, text=True)

    def test_display_mode_uses_each_hosts_workspace_layout(self):
        self.mock('hyprctl', '''
if [[ "$*" == 'monitors -j' ]]; then
    printf '%s' "$TEST_MONITORS"
else
    printf '%s\\n' "$*" >> "$TEST_ROOT/display.log"
fi''')
        cases = [
            ('home-hp-victus', 'HDMI-A-1', 'eDP-1', 'HDMI-A-1'),
            ('micro-star-international-co-ltd-gf63-thin-10sc', 'HDMI-A-2', 'HDMI-A-2', 'eDP-1'),
            ('home-hp-victus', None, 'eDP-1', 'eDP-1'),
            ('micro-star-international-co-ltd-gf63-thin-10sc', None, 'eDP-1', 'eDP-1'),
        ]
        for host, external, main, secondary in cases:
            with self.subTest(host=host, external=external):
                self.env['DOTFILES_HOST'] = host
                self.env['TEST_MONITORS'] = ('[{"name":"eDP-1"}' +
                                             (',{"name":"' + external + '"}' if external else '') + ']')
                log = self.root / 'display.log'
                log.unlink(missing_ok=True)
                result = self.run_script('display-mode', 'normal')
                self.assertEqual(result.returncode, 0, result.stderr)
                commands = log.read_text().splitlines()
                for workspace in range(1, 11):
                    monitor = main if workspace <= 9 else secondary
                    self.assertIn(
                        "eval hl.dispatch(hl.dsp.workspace.move({ workspace = '%s', monitor = '%s' }))"
                        % (workspace, monitor), commands)

    def test_hyprland_host_resolver_handles_reaped_child(self):
        config = (REPO / '.config/hypr/hyprland.lua').read_text()
        resolver = config[config.index('local function resolve_host_id()'):
                          config.index('-- Defaults,')]
        probe = self.root / 'resolver.lua'
        probe.write_text('''
local host_id, close_ok, close_reason, close_code
io.popen = function()
    return {
        read = function() return host_id end,
        close = function() return close_ok, close_reason, close_code end,
    }
end
''' + resolver + '''
host_id = "micro-star-international-co-ltd-gf63-thin-10sc"
close_ok, close_reason, close_code = nil, "No child processes", 10
assert(resolve_host_id() == host_id, "reaped child discarded valid host id")
close_ok, close_reason, close_code = nil, "exit", 1
assert(resolve_host_id() == nil, "failed resolver accepted")
close_ok, close_reason, close_code = true, "exit", 0
assert(resolve_host_id() == host_id)
host_id = "../invalid"
assert(resolve_host_id() == nil, "invalid host id accepted")
host_id = nil
assert(resolve_host_id() == nil, "empty output accepted")
''')
        result = subprocess.run(['lua', str(probe)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_failed_recording_does_not_report_saved(self):
        self.mock('xdg-user-dir', 'printf "%s\\n" "$TEST_ROOT"')
        self.mock('wf-recorder', 'exit 1')
        result = self.run_script('screen-record', 'fullscreen')
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn('recording saved', (self.root / 'notifications').read_text())
        self.assertFalse((self.root / 'screen-record.pid').exists())

    def test_successful_recording_reports_existing_file(self):
        self.mock('xdg-user-dir', 'printf "%s\\n" "$TEST_ROOT"')
        self.mock('wf-recorder', 'while [[ "$1" != -f ]]; do shift; done; printf video > "$2"')
        self.assertEqual(self.run_script('screen-record', 'fullscreen').returncode, 0)
        self.assertIn('recording saved', (self.root / 'notifications').read_text())
        self.assertEqual(len(list((self.root / 'Recordings').glob('*.mkv'))), 1)

    def test_failed_vpn_does_not_report_success(self):
        self.mock('nmcli', """
case "$*" in
  *NAME,TYPE,ACTIVE*) echo 'Work VPN:vpn:no' ;;
  *WIFI*) echo disabled ;;
  'connection up '*) exit 1 ;;
esac""")
        self.mock('fuzzel', 'head -n 1')
        self.run_script('network-menu')
        notices = (self.root / 'notifications').read_text()
        self.assertIn('VPN Failed', notices)
        self.assertNotIn('VPN Updated', notices)

    def test_vpn_name_with_spaces_and_colon(self):
        self.mock('nmcli', '''
case "$*" in
  *NAME,TYPE,ACTIVE*) printf 'Work VPN\\\\: EU:vpn:no\\n' ;;
  *WIFI*) echo disabled ;;
  'connection up '*) printf '%s' "$3" > "$TEST_ROOT/selected" ;;
esac''')
        self.mock('fuzzel', 'head -n 1')
        self.assertEqual(self.run_script('network-menu').returncode, 0)
        self.assertEqual((self.root / 'selected').read_text(), 'Work VPN: EU')

    def test_wifi_ssid_with_colon_and_backslash(self):
        self.mock('nmcli', '''
case "$*" in
  *WIFI*) echo enabled ;;
  *IN-USE,SSID,SIGNAL,SECURITY*) printf ':Office\\\\:Lab\\\\\\\\Guest:80:--\\n' ;;
  'device wifi connect '*) printf '%s' "$4" > "$TEST_ROOT/selected" ;;
esac''')
        self.mock('fuzzel', '''
if [[ "$*" == *'Wi-Fi:'* ]]; then head -n 1; else
    cat >/dev/null; echo 'Scan & Connect to Wi-Fi'
fi''')
        self.assertEqual(self.run_script('network-menu').returncode, 0)
        self.assertEqual((self.root / 'selected').read_text(), 'Office:Lab\\Guest')

    def test_waybar_command_buffer_has_no_terminator(self):
        source = self.root / 'probe.c'
        source.write_text('''#define write probe_write
#define send probe_send
#include "''' + str(REPO / '.config/hypr/waybar-fix.c') + '''"
#include <stdlib.h>
int main(void) {
    const char *commands[] = {"dispatch workspace 1",
        "dispatch focusworkspaceoncurrentmonitor 2"};
    for (int i = 0; i < 2; ++i) {
        size_t n = strlen(commands[i]);
        char *p = malloc(n), out[512];
        memcpy(p, commands[i], n);
        int result = transform_cmd(p, n, out, sizeof(out));
        free(p);
        if (result <= 0 || !strstr(out, i == 0 ? "\\\"1\\\"" : "\\\"2\\\"")) return 1;
    }
    return 0;
}
''')
        binary = self.root / 'probe'
        subprocess.run(['gcc', '-fsanitize=address', '-g', str(source), '-ldl',
                        '-o', str(binary)], check=True)
        result = subprocess.run([str(binary)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_bedtime_mode_toggle_and_restore(self):
        self.mock('hyprsunset', 'exit 0')
        self.mock('hyprctl', '''
case "$*" in
  *"hyprsunset temperature"*) printf '%s\n' "$*" >> "$TEST_ROOT/hyprctl.log" ;;
  *"hyprsunset identity"*) printf '%s\n' "$*" >> "$TEST_ROOT/hyprctl.log" ;;
esac
echo ok
''')
        self.mock('brightnessctl', '''
case "$*" in
  *"-c backlight g"*) echo 30000 ;;
  *"-c backlight s"*) printf '%s\n' "$*" >> "$TEST_ROOT/brightness.log" ;;
esac
''')
        # Initial status
        res = self.run_script('bedtime-mode', 'status', '--raw')
        self.assertEqual(res.stdout.strip(), 'off')

        # Toggle on
        res = self.run_script('bedtime-mode', 'toggle')
        self.assertEqual(res.returncode, 0)
        res = self.run_script('bedtime-mode', 'status', '--raw')
        self.assertEqual(res.stdout.strip(), 'on')
        self.assertIn('3000', (self.root / 'hyprctl.log').read_text())
        self.assertIn('10%', (self.root / 'brightness.log').read_text())

        # Toggle off
        res = self.run_script('bedtime-mode', 'toggle')
        self.assertEqual(res.returncode, 0)
        res = self.run_script('bedtime-mode', 'status', '--raw')
        self.assertEqual(res.stdout.strip(), 'off')
        self.assertIn('identity', (self.root / 'hyprctl.log').read_text())
        self.assertIn('30000', (self.root / 'brightness.log').read_text())

