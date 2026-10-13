"""Verify package routing without installing packages or invoking sudo."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

REPO = Path(__file__).resolve().parents[1]


class PackageInstallTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='dotfiles-packages-')
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.bin = self.root / 'bin'
        self.bin.mkdir()
        self.calls = self.root / 'calls'
        self.env = dict(os.environ, PATH=str(self.bin), TEST_CALLS=str(self.calls))
        for command in ('bash', 'readlink', 'dirname'):
            (self.bin / command).symlink_to(shutil.which(command))
        self.mock('sudo')

    def mock(self, command, code=0):
        path = self.bin / command
        path.write_text('#!' + shutil.which('python') + '\n'
                        'import json, os, sys\n'
                        'with open(os.environ["TEST_CALLS"], "a") as log:\n'
                        '    log.write(json.dumps(sys.argv) + "\\n")\n'
                        f'sys.exit({code})\n')
        path.chmod(0o755)

    def run_installer(self, *categories):
        return subprocess.run([str(REPO / 'scripts/install-packages.sh'), *categories],
                              env=self.env, text=True, capture_output=True)

    def read_calls(self):
        if not self.calls.exists():
            return []
        return [[Path(call[0]).name, *call[1:]]
                for call in map(json.loads, self.calls.read_text().splitlines())]

    def test_default_packages_do_not_require_aur_helper(self):
        result = self.run_installer('all')
        self.assertEqual(result.returncode, 0, result.stderr)
        calls = self.read_calls()
        self.assertEqual(len(calls), 1)
        self.assertEqual(calls[0][:4], ['sudo', 'pacman', '-S', '--needed'])
        self.assertIn('nautilus', calls[0])
        self.assertIn('sushi', calls[0])
        self.assertIn('papers', calls[0])
        self.assertNotIn('thunar', calls[0])
        self.assertNotIn('emdash-bin', calls[0])

    def test_mixed_categories_route_aur_to_unprivileged_helper(self):
        self.mock('yay')
        result = self.run_installer('desktop', 'aur')
        self.assertEqual(result.returncode, 0, result.stderr)
        repository, aur = self.read_calls()
        self.assertEqual(repository[:4], ['sudo', 'pacman', '-S', '--needed'])
        self.assertNotIn('nautilus-open-any-terminal', repository)
        self.assertEqual(aur, ['yay', '-S', '--needed', 'nautilus-open-any-terminal',
                               'orca-ide-bin', 'open-design-desktop', 'artcraft-launcher'])

    def test_aur_falls_back_to_paru(self):
        self.mock('paru')
        result = self.run_installer('aur')
        self.assertEqual(result.returncode, 0, result.stderr)
        calls = self.read_calls()
        self.assertEqual(len(calls), 1)
        self.assertEqual(calls[0][0], 'paru')

    def test_missing_helper_fails_before_installing_anything(self):
        result = self.run_installer('desktop', 'aur')
        self.assertEqual(result.returncode, 127)
        self.assertIn('requires yay or paru', result.stderr)
        self.assertEqual(self.read_calls(), [])

    def test_repository_failure_stops_before_aur(self):
        self.mock('sudo', code=1)
        self.mock('yay')
        result = self.run_installer('desktop', 'aur')
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(len(self.read_calls()), 1)
