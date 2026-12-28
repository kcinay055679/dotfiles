import re
import shlex

# newer git: "'x' is already used by worktree at '/path'"
# older git: "'x' is already checked out at '/path'"
PATTERN = re.compile(r"is already (?:used by worktree|checked out) at '([^']+)'")

requires_output = True
priority = 900  # lower = shown first; default rules use 1000


def match(command):
    return bool(PATTERN.search(command.output))


def get_new_command(command):
    path = PATTERN.search(command.output).group(1)
    return "cd " + shlex.quote(path)
