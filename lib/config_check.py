"""Validate JSONC and the workspace agreement between each host's configs."""
import json
from pathlib import Path
import re
import sys

# Match strings first, so comment markers and commas inside strings stay intact.
STRINGS_AND_COMMENTS = re.compile(r'"(?:\\.|[^"\\])*"|//[^\n]*|/\*.*?\*/', re.S)
STRINGS_AND_COMMAS = re.compile(r'"(?:\\.|[^"\\])*"|,\s*(?=[}\]])', re.S)


def load_jsonc(path):
    def strip_comment(match):
        token = match.group()
        return token if token.startswith('"') else re.sub(r'[^\n]', ' ', token)

    text = STRINGS_AND_COMMENTS.sub(strip_comment, Path(path).read_text())
    text = STRINGS_AND_COMMAS.sub(
        lambda match: match.group() if match.group().startswith('"') else match.group()[1:], text)
    return json.loads(text)


def check_repo(root):
    paths = [root / ".config/waybar/config.jsonc", *sorted((root / ".config/zed").glob("*.json")),
             *sorted((root / "hosts").glob("*/waybar.jsonc"))]
    for path in paths:
        try:
            config = load_jsonc(path)
            if path.parent.parent.name == "hosts":
                lua = (path.parent / "hypr.lua").read_text()
                count = re.search(r'^WORKSPACE_COUNT\s*=\s*(\d+)', lua, re.M)
                if not count:
                    raise ValueError("missing WORKSPACE_COUNT")
                expected = set(range(1, int(count.group(1)) + 1))
                workspaces = config["hyprland/workspaces"]["persistent-workspaces"]
                actual = {number for numbers in workspaces.values() for number in numbers}
                if actual != expected:
                    raise ValueError(f"workspace numbers {sorted(actual)} disagree with WORKSPACE_COUNT")
        except (ValueError, KeyError, OSError) as error:
            raise ValueError(f"{path.relative_to(root)}: {error}") from error


if __name__ == "__main__":
    try:
        check_repo(Path(__file__).resolve().parents[1])
    except ValueError as error:
        print(error, file=sys.stderr)
        sys.exit(1)
