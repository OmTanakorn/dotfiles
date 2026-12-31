"""Status adapter checks for hyprland-lua and absent optional services."""
import importlib.util
import json
from pathlib import Path
import unittest
from unittest.mock import patch
import subprocess
import tempfile

SOURCE = Path(__file__).resolve().parents[1] / '.config/quickshell/desktop/status.py'
spec = importlib.util.spec_from_file_location('desktop_status', SOURCE)
status = importlib.util.module_from_spec(spec)
spec.loader.exec_module(status)
action_spec = importlib.util.spec_from_file_location('desktop_actions', SOURCE.with_name('actions.py'))
actions = importlib.util.module_from_spec(action_spec)
action_spec.loader.exec_module(actions)


class QuickshellStatusTest(unittest.TestCase):
    def test_backlight_machine_output_and_missing_hardware(self):
        self.assertEqual(status.brightness('intel_backlight,backlight,600,50%,1200'), 50)
        self.assertIsNone(status.brightness(''))
        self.assertIsNone(status.brightness('malformed'))

    def test_control_center_unavailable_services_are_explicit(self):
        collector = status.Status()
        with patch.object(status, 'run', return_value=''), patch.object(status.Path, 'glob', return_value=[]):
            collector.slow()
        self.assertIsNone(collector.data['wifiEnabled'])
        self.assertFalse(collector.data['bluetoothAvailable'])
        self.assertFalse(collector.data['dndAvailable'])
        self.assertIsNone(collector.data['brightness'])
        self.assertIsNone(collector.data['powerProfile'])

    def test_ethernet_does_not_appear_as_wifi_connection(self):
        def run(*args, **kwargs):
            if args[0] == 'nmcli' and args[-1] == 'status':
                return 'ethernet:connected:Wired LAN\nwifi:disconnected:--'
            if args == ('nmcli', 'radio', 'wifi'):
                return 'enabled'
            return ''
        collector = status.Status()
        with patch.object(status, 'run', side_effect=run), patch.object(status.Path, 'glob', return_value=[]):
            collector.slow()
        self.assertEqual(collector.data['network'], 'Wired LAN')
        self.assertTrue(collector.data['wifiEnabled'])
        self.assertIsNone(collector.data['wifiNetwork'])

    def test_memory_uses_available_including_reclaimable_cache(self):
        self.assertEqual(status.memory_percent('MemTotal: 1000 kB\nMemFree: 10 kB\nMemAvailable: 600 kB'), 40)
        self.assertIsNone(status.memory_percent(''))

    def test_volume_missing_muted_and_above_one_hundred(self):
        for output, expected in [('', {'percent': None, 'muted': False}),
                                 ('Volume: 0.30 [MUTED]', {'percent': 30, 'muted': True}),
                                 ('Volume: 1.25', {'percent': 125, 'muted': False})]:
            with self.subTest(output=output), patch.object(status, 'run', return_value=output):
                self.assertEqual(status.volume('sink'), expected)

    def test_lua_ipc_persistent_workspaces_and_keyboard_fallback(self):
        responses = {
            'monitors': [{'name': 'eDP-1', 'activeWorkspace': {'id': 10}}],
            'workspaces': [{'id': 10, 'windows': 2}, {'id': -99}],
            'workspacerules': [{'workspaceString': '1', 'enabled': True},
                               {'workspaceString': '2', 'enabled': False},
                               {'workspaceString': 'special:terminal'}],
            status.URGENT_WORKSPACES: [],
            'devices': {'keyboards': [{'name': 'at-translated-set-2-keyboard',
                                       'main': False, 'active_keymap': 'Thai'}]},
        }
        calls = []

        def command(*args, **kwargs):
            calls.append(args)
            return json.dumps(responses[args[-1]]) if args[0] == 'hyprctl' else ''

        collector = status.Status()
        collector.slow_at = float('inf')
        with patch.object(status, 'run', side_effect=command):
            data = collector.sample()
        self.assertEqual(data['workspaceIds'], [1, 10])
        self.assertEqual(data['layout'], 'TH')
        self.assertEqual(data['keyboard'], 'at-translated-set-2-keyboard')
        self.assertIn(('hyprctl', '-j', 'monitors'), calls)

    def test_unavailable_services_still_emit_json_and_retain_last_workspace(self):
        collector = status.Status()
        collector.data['workspaceIds'] = [1, 10]
        with patch.object(status, 'run', return_value=''), patch.object(status.Path, 'glob', return_value=[]):
            data = collector.sample()
        self.assertEqual(data['workspaceIds'], [1, 10])
        self.assertEqual(data['network'], 'Offline')
        self.assertIsNone(data['battery'])
        self.assertIsNone(data['temperature'])
        self.assertIsNone(data['audio']['percent'])
        json.dumps(data)

    def test_workspace_urgency_updates_and_clears_when_acknowledged(self):
        collector = status.Status()
        collector.slow_at = float('inf')
        urgent_ids = [9, 10]

        def command(*args, **kwargs):
            if args == ('hyprctl', '-j', 'monitors'):
                return '[{"name": "eDP-1", "activeWorkspace": {"id": 1}}]'
            if args == ('hyprctl', '-j', 'repl', status.URGENT_WORKSPACES):
                return json.dumps(urgent_ids)
            return ''

        with patch.object(status, 'run', side_effect=command):
            self.assertEqual(collector.sample()['urgentWorkspaceIds'], [9, 10])
            urgent_ids = [10]
            self.assertEqual(collector.sample()['urgentWorkspaceIds'], [10])
            urgent_ids = []
            self.assertEqual(collector.sample()['urgentWorkspaceIds'], [])

    def test_battery_rate_from_energy_and_charge_counters(self):
        with tempfile.TemporaryDirectory() as tmp:
            bat = Path(tmp)
            for name, value in {'status': 'Discharging', 'power_now': '15000000',
                                'energy_now': '30000000', 'energy_full': '60000000'}.items():
                (bat / name).write_text(value)
            self.assertEqual(status.battery_rate(bat), {'watts': 15.0, 'minutes': 120})
            (bat / 'status').write_text('Charging')
            self.assertEqual(status.battery_rate(bat)['minutes'], 120)
            (bat / 'status').write_text('Full')
            self.assertIsNone(status.battery_rate(bat)['minutes'])
            for name in ('power_now', 'energy_now', 'energy_full'):
                (bat / name).unlink()
            self.assertEqual(status.battery_rate(bat), {'watts': None, 'minutes': None})

    def test_top_apps_groups_processes_and_ignores_renamed_or_idle(self):
        before = {'10': ('firefox', 100), '11': ('firefox', 50), '12': ('idle', 7)}
        after = {'10': ('firefox', 150), '11': ('firefox', 75), '12': ('idle', 7), '13': ('new', 20)}
        with patch.object(status.os, 'sysconf', return_value=100):
            apps = status.top_apps(before, after, 1.0)
        self.assertEqual(apps, [{'name': 'firefox', 'cpu': 75}, {'name': 'new', 'cpu': 20}])
        self.assertEqual(status.top_apps({}, after, 1.0), [])

    def test_discrete_gpu_state_reads_sysfs_only(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            driver = root / 'drivers/nvidia'
            driver.mkdir(parents=True)
            for pci, cls, drv in (('0000:01:00.0', '0x030000', driver), ('0000:06:00.0', '0x030000', None)):
                device = root / 'devices' / pci
                (device / 'power').mkdir(parents=True)
                (device / 'class').write_text(cls)
                (device / 'power/runtime_status').write_text('suspended')
                if drv:
                    (device / 'driver').symlink_to(drv)
            self.assertEqual(status.discrete_gpus(root / 'devices'), [{'name': 'NVIDIA', 'state': 'suspended'}])


class ControlCenterActionsTest(unittest.TestCase):
    def test_invalid_values_never_start_a_process(self):
        for action, value in [('brightness', '0'), ('volume', '151'),
                              ('microphone', '101'), ('volume', 'nan'),
                              ('volume', 'inf'), ('wifi', 'on; reboot'),
                              ('power-profile', 'invalid'), ('unknown', 'on')]:
            with self.subTest(action=action, value=value), patch.object(actions.subprocess, 'run') as run:
                self.assertFalse(actions.execute(action, value)['ok'])
                run.assert_not_called()

    def test_profiles_use_existing_policy_owner(self):
        self.assertEqual(actions.command_for('power-profile', 'performance'),
                         ['battery-saver', 'profile', 'performance'])
        self.assertEqual(actions.command_for('power-profile', 'auto'), ['battery-saver', 'auto'])

    def test_microphone_and_output_are_separate_targets(self):
        self.assertIn('@DEFAULT_AUDIO_SINK@', actions.command_for('volume', '76'))
        self.assertIn('@DEFAULT_AUDIO_SOURCE@', actions.command_for('microphone', '30'))
        self.assertEqual(actions.command_for('brightness', '50'),
                         ['brightnessctl', '-c', 'backlight', 'set', '50%', '-q'])

    def test_failed_command_and_bluetooth_dbus_failure_do_not_report_success(self):
        for action, returncode, output in [('wifi', 1, 'Not authorized'),
                                          ('bluetooth', 0, 'Failed to set power on: org.bluez.Error.Failed')]:
            with self.subTest(action=action), patch.object(actions.subprocess, 'run', return_value=
                    subprocess.CompletedProcess([], returncode, stdout=output, stderr='')):
                result = actions.execute(action, 'on')
                self.assertFalse(result['ok'])
                self.assertIn(output, result['message'])

    def test_unavailable_or_timed_out_tool_reports_error(self):
        for error in [FileNotFoundError('missing command'), subprocess.TimeoutExpired('nmcli', 20)]:
            with self.subTest(error=error), patch.object(actions.subprocess, 'run', side_effect=error):
                self.assertFalse(actions.execute('wifi', 'on')['ok'])

    def test_success_and_dnd_removal(self):
        self.assertEqual(actions.command_for('dnd', 'off'), ['makoctl', 'mode', '-r', 'do-not-disturb'])
        with patch.object(actions.subprocess, 'run', return_value=
                subprocess.CompletedProcess([], 0, stdout='', stderr='')):
            self.assertEqual(actions.execute('volume', '76'), {'ok': True, 'message': ''})
