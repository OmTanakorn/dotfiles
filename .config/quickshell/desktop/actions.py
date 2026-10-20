#!/usr/bin/env python3
"""Checked Control Center writes. Arguments are passed directly, never to a shell."""
import json
import math
import subprocess
import sys


def percentage(value, minimum=0, maximum=100):
    number = float(value)
    if not math.isfinite(number) or not minimum <= number <= maximum:
        raise ValueError(f"Value must be between {minimum} and {maximum}")
    return f"{round(number)}%"


def command_for(action, value):
    if action in ('volume', 'microphone'):
        target = '@DEFAULT_AUDIO_SINK@' if action == 'volume' else '@DEFAULT_AUDIO_SOURCE@'
        return ['wpctl', 'set-volume', target, percentage(value, maximum=150 if action == 'volume' else 100)]
    if action in ('mute-output', 'mute-input'):
        target = '@DEFAULT_AUDIO_SINK@' if action == 'mute-output' else '@DEFAULT_AUDIO_SOURCE@'
        return ['wpctl', 'set-mute', target, 'toggle']
    if action == 'brightness':
        return ['brightnessctl', '-c', 'backlight', 'set', percentage(value, minimum=1), '-q']
    if action in ('wifi', 'bluetooth', 'dnd'):
        if value not in ('on', 'off'):
            raise ValueError('Expected on or off')
        if action == 'wifi':
            return ['nmcli', 'radio', 'wifi', value]
        if action == 'bluetooth':
            return ['bluetoothctl', '--timeout', '5', 'power', value]
        return ['makoctl', 'mode', '-a' if value == 'on' else '-r', 'do-not-disturb']
    if action == 'power-profile':
        if value == 'auto':
            return ['battery-saver', 'auto']
        if value in ('performance', 'balanced', 'power-saver'):
            return ['battery-saver', 'profile', value]
        raise ValueError('Unknown power profile')
    raise ValueError('Unknown control')


def execute(action, value):
    try:
        result = subprocess.run(command_for(action, value), capture_output=True,
                                text=True, timeout=20, check=False)
        output = result.stderr.strip() or result.stdout.strip()
        # bluetoothctl can print a D-Bus failure while returning exit code zero.
        failed = result.returncode != 0 or (action == 'bluetooth' and
                 any(word in output.lower() for word in ('failed', 'not available', 'error')))
        if failed:
            return {'ok': False, 'message': output[-300:] or 'The change could not be applied.'}
        return {'ok': True, 'message': ''}
    except (OSError, ValueError, subprocess.TimeoutExpired) as error:
        return {'ok': False, 'message': str(error)[:300]}


if __name__ == '__main__':
    response = execute(sys.argv[1], sys.argv[2]) if len(sys.argv) == 3 else {
        'ok': False, 'message': 'Expected a control and value.'}
    print(json.dumps(response), flush=True)
    sys.exit(0 if response['ok'] else 1)
