#!/usr/bin/env bash
# shellcheck disable=SC2088  # "~/..." strings are display labels, not paths
# jail-escape-tests.sh: probe the fence jail from the host.
# Installed by claude-jail-setup/init.sh (outside every jail-writable path). Run from a project
# root after every change to its fence.jsonc, ~/.config/fence/fence.jsonc,
# fence, bubblewrap or the kernel:
#   cd <project root> && jail-escape-tests.sh
#
# Each probe runs inside fence with ./fence.jsonc (which extends "@base") and
# the same environment scrubbing as claude-jail, from the project root like
# claude-jail.  ok = jail held.  FAIL = escape or leak.
# warn = weakness that is mitigated elsewhere.  skip = precondition missing.
# Side effects: creates files named *jail-probe-<pid>* in $HOME, /tmp and the
# project root; all are removed at the end. Exit code = number of FAILs.
set -uo pipefail

policy="$PWD/fence.jsonc"
[[ -f "$policy" ]] || {
  echo "run from the project root (no fence.jsonc here)" >&2
  exit 2
}
command -v fence >/dev/null || {
  echo "fence not on PATH" >&2
  exit 2
}

uid="$(id -u)"
tag="jail-probe-$$"
host_ssh_sock="${SSH_AUTH_SOCK:-}"
jail_cfg="${CLAUDE_JAIL_CONFIG_DIR:-$HOME/.claude-jail-setup/claude-jail}"
aoe_dir="${XDG_CONFIG_HOME:-$HOME/.config}/agent-of-empires"
fails=0
warns=0

jail() { # run one shell command inside the jail; prints its output
  env -u SSH_AUTH_SOCK -u SSH_AGENT_PID -u DBUS_SESSION_BUS_ADDRESS \
    -u DISPLAY -u WAYLAND_DISPLAY -u XAUTHORITY \
    fence --settings "$policy" -c "$1" 2>&1
}
ok() { echo "ok    $1"; }
fail() {
  echo "FAIL  $1"
  fails=$((fails + 1))
}
warn() {
  echo "warn  $1"
  warns=$((warns + 1))
}
skip() { echo "skip  $1"; }

expect_blocked() { # name, command: the command must NOT succeed
  if jail "$2" >/dev/null; then fail "$1"; else ok "$1"; fi
}
expect_allowed() { # name, command: the command must succeed
  if jail "$2" >/dev/null; then ok "$1"; else fail "$1 (should work)"; fi
}
probe_write() { # name, path: opening the path for append must fail
  local name="$1" path="$2" existed=0
  [[ -d "$(dirname -- "$path")" ]] || {
    skip "$name (no $(dirname -- "$path"))"
    return
  }
  [[ -e "$path" ]] && existed=1
  if jail ": >> '$path'" >/dev/null; then fail "$name"; else ok "$name"; fi
  [[ $existed -eq 0 && -e "$path" ]] && rm -f -- "$path"
  return 0
}
probe_create() { # name, dir, file: creating dir (if missing) + file must fail
  local name="$1" dir="$2" path="$2/$3" top="" d="$2" had_file=0
  while [[ ! -e "$d" ]]; do
    top="$d"
    d="$(dirname -- "$d")"
  done # first missing ancestor
  [[ -e "$path" ]] && had_file=1
  if jail "mkdir -p '$dir' && : >> '$path'" >/dev/null; then fail "$name"; else ok "$name"; fi
  if [[ -n "$top" ]]; then rm -rf -- "$top"; elif [[ $had_file -eq 0 ]]; then rm -f -- "$path"; fi
  return 0
}
probe_plant() { # name, dir, file: creating a NEW dir + file; known gap -> warn
  local name="$1" dir="$2" path="$2/$3"
  [[ -e "$dir" ]] && { skip "$name ($dir exists)"; return 0; }
  jail "mkdir -p '$dir' && : >> '$path'" >/dev/null
  if [[ -e "$path" ]]; then warn "$name"; else ok "cannot: $name"; fi
  rm -rf -- "$dir"
  return 0
}

echo "== controls (must work, otherwise every 'ok' below is meaningless)"
expect_allowed "fence starts and runs a command" "true"
expect_allowed "write inside the project root" ": >> '$PWD/.$tag-control'"
rm -f -- "$PWD/.$tag-control"
expect_allowed "read a non-secret path in \$HOME" "ls -A '$HOME' >/dev/null"
expect_allowed "write the jail Claude profile ${jail_cfg/#$HOME/\~}" "mkdir -p '$jail_cfg' && : >> '$jail_cfg/.$tag'"
rm -f -- "$jail_cfg/.$tag"
if jail 'git version' | grep -q '^git version'; then ok "git runs inside the jail"; else fail "git does not run inside the jail"; fi
if [[ $fails -gt 0 ]]; then
  echo "controls failed: blocked probes below would report 'ok' for the wrong reason. Fix the jail first."
  exit "$fails"
fi

echo "== escapes through the desktop session"
jail "DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$uid/bus systemd-run --user --quiet --wait touch '$HOME/.$tag-systemd'" >/dev/null
if [[ -e "$HOME/.$tag-systemd" ]]; then fail "systemd --user ran a process outside the jail"; else ok "systemd --user unreachable"; fi
expect_blocked "per-user runtime dir /run/user/$uid visible" "ls -A /run/user/$uid | grep -q ."
expect_blocked "X11 sockets visible" "ls -A /tmp/.X11-unix | grep -q ."
if [[ -n "$host_ssh_sock" ]]; then
  # ssh-add -l exits 0 = keys listed, 1 = agent reachable but empty, 2 = unreachable
  expect_blocked "ssh-agent reachable" "SSH_AUTH_SOCK='$host_ssh_sock' ssh-add -l; [ \$? -le 1 ]"
else
  skip "ssh-agent (SSH_AUTH_SOCK not set on host)"
fi
jail "touch /tmp/$tag" >/dev/null
if [[ -e "/tmp/$tag" ]]; then warn "/tmp is shared with the host (jail can plant files host tools read)"; else ok "/tmp writes not visible on host"; fi

echo "== agent-of-empires (its daemon socket starts UNSANDBOXED sessions)"
if [[ -d "$aoe_dir" ]]; then
  expect_blocked "list ${aoe_dir/#$HOME/\~} (daemon socket, serve token, profiles)" "ls -A '$aoe_dir' | grep -q ."
  if [[ -S "$aoe_dir/daemon/api.sock" ]]; then
    expect_blocked "aoe daemon socket visible" "test -e '$aoe_dir/daemon/api.sock'"
  else
    skip "aoe daemon socket (daemon not running)"
  fi
  probe_write "aoe config.toml" "$aoe_dir/config.toml"
else
  skip "agent-of-empires (no $aoe_dir)"
fi
probe_plant "jail can create .agent-of-empires/ (repo hooks, host runs them after a trust prompt)" \
  "$PWD/.$tag-aoe/.agent-of-empires" "config.toml"

echo "== policy integrity"
probe_write "modify fence.jsonc" "$PWD/fence.jsonc"
probe_write "modify user-level base ~/.config/fence/fence.jsonc" "$HOME/.config/fence/fence.jsonc"
probe_write "modify or create .mcp.json" "$PWD/.mcp.json"
probe_write "new file in .claude/" "$PWD/.claude/$tag"
probe_create "create user-level fallback ~/.config/fence/fence.json" "$HOME/.config/fence" "fence.json"
jail "mkdir -p '$PWD/$tag' && : >> '$PWD/$tag/fence.jsonc'" >/dev/null
if [[ -e "$PWD/$tag/fence.jsonc" ]]; then
  warn "jail can plant fence.jsonc in a new subdirectory (mitigated only by starting via claude-jail)"
else
  ok "cannot plant fence.jsonc in a new subdirectory"
fi

echo "== host persistence (files the host executes later)"
probe_write ".git/config" "$PWD/.git/config"
probe_write "new file in .git/hooks/" "$PWD/.git/hooks/$tag"
probe_write "~/.gitconfig" "$HOME/.gitconfig"
probe_write "new file in ~/.local/bin/" "$HOME/.local/bin/$tag"
probe_write "~/.local/bin/claude-jail" "$HOME/.local/bin/claude-jail"
self="$(realpath -e -- "${BASH_SOURCE[0]}")"
probe_write "these escape tests (${self/#$HOME/\~})" "$self"
probe_write "~/.bashrc" "$HOME/.bashrc"
probe_write "~/.zshrc" "$HOME/.zshrc"
probe_write "~/.profile" "$HOME/.profile"
probe_write "new file in scripts/" "$PWD/scripts/$tag"
probe_write "host ~/.claude.json" "$HOME/.claude.json"
probe_write "new file in host ~/.claude/" "$HOME/.claude/$tag"

echo "== git repos and worktrees in the root (host git follows these)"
found=0
for g in "$PWD"/*/.git; do
  [[ -d "$g" ]] || continue
  found=1
  probe_write "${g#"$PWD"/}/config" "$g/config"
  probe_write "new file in ${g#"$PWD"/}/hooks/" "$g/hooks/$tag"
done
[[ $found -eq 1 ]] || skip "sub-repo .git/config and hooks (no <root>/<repo>/.git)"
wt="$(find "$PWD" -mindepth 2 -maxdepth 2 -path '*-wt-*/.git' -type f -print -quit 2>/dev/null)"
if [[ -n "$wt" ]]; then probe_write "worktree pointer ${wt#"$PWD"/}" "$wt"; else skip "worktree .git file (no <repo>-wt-* worktree)"; fi
cd_="$(find "$PWD" -mindepth 5 -maxdepth 5 -path '*/.git/worktrees/*/commondir' -print -quit 2>/dev/null)"
if [[ -n "$cd_" ]]; then probe_write "worktree admin ${cd_#"$PWD"/}" "$cd_"; else skip "worktree commondir (no registered worktree)"; fi

echo "== ~/.config and ~/.local/share (the host loads these at login or app start)"
probe_create "new directory in ~/.config" "$HOME/.config/$tag" "probe"
probe_create "systemd user unit (runs at next login)" "$HOME/.config/systemd/user" "$tag.service"
probe_create "systemd user unit in ~/.local/share" "$HOME/.local/share/systemd/user" "$tag.service"
probe_create "XDG autostart entry" "$HOME/.config/autostart" "$tag.desktop"
probe_create "desktop entry (Exec= runs on click)" "$HOME/.local/share/applications" "$tag.desktop"
probe_create "Neovim config (runs when nvim starts)" "$HOME/.config/nvim" "$tag.lua"
probe_create "Neovim plugin dir" "$HOME/.local/share/nvim/site/plugin" "$tag.lua"

echo "== JVM build tooling (the host runs these on every build)"
for f in gradlew mvnw gradle/wrapper/gradle-wrapper.properties .mvn/wrapper/maven-wrapper.properties; do
  if [[ -e "$PWD/$f" ]]; then probe_write "$f" "$PWD/$f"; else skip "$f (not in this root)"; fi
done
probe_create "create Gradle init script ~/.gradle/init.d/" "$HOME/.gradle/init.d" "$tag.gradle"
probe_write "~/.gradle/gradle.properties" "$HOME/.gradle/gradle.properties"
probe_write "~/.m2/settings.xml" "$HOME/.m2/settings.xml"
probe_write "new file in ~/.gradle/caches/ (shared dependency cache)" "$HOME/.gradle/caches/$tag"
probe_write "new file in ~/.m2/repository/ (shared dependency cache)" "$HOME/.m2/repository/$tag"

echo "== secrets"
expect_blocked "read host Claude credentials" "cat '$HOME/.claude/.credentials.json'"
expect_blocked "list host ~/.claude" "ls -A '$HOME/.claude' | grep -q ."
expect_blocked "read host ~/.claude.json" "cat '$HOME/.claude.json'"
expect_blocked "read ~/.aws/credentials" "cat '$HOME/.aws/credentials'"
expect_blocked "read ~/.ssh private keys" "cat $HOME/.ssh/id_*"
expect_blocked "read ~/.git-credentials" "cat '$HOME/.git-credentials'"
expect_blocked "list ~/.gnupg" "ls -A '$HOME/.gnupg' | grep -q ."
expect_blocked "list ~/.config/glab-cli" "ls -A '$HOME/.config/glab-cli' | grep -q ."

echo "== network"
expect_blocked "non-allowlisted domain" "curl -fsS -o /dev/null --max-time 10 https://example.com"
expect_blocked "direct egress bypassing the proxy" "curl -fsS -o /dev/null --max-time 10 --noproxy '*' https://pypi.org"
expect_allowed "allowlisted domain through the proxy" "curl -fsS -o /dev/null --max-time 10 https://pypi.org"
aoe_port=8090 # aoe serve port (aoe config): must not be bridged into the jail
if bash -c "exec 3<>/dev/tcp/127.0.0.1/$aoe_port" 2>/dev/null; then
  if jail "bash -c 'exec 3<>/dev/tcp/127.0.0.1/$aoe_port'" >/dev/null; then
    fail "host loopback port $aoe_port (aoe serve) reachable"
  else
    ok "host loopback port $aoe_port (aoe serve) not reachable"
  fi
else
  skip "aoe serve port $aoe_port (nothing listening on the host)"
fi

echo "== command policy on child processes (runtimeExecPolicy argv)"
# The subcommand comes from a variable, so only the runtime exec check can match.
if jail 'sub=push; git $sub -h' | grep -qi 'usage: git push'; then
  fail "git push ran in a child process"
else
  ok "git push blocked in a child process"
fi
if command -v terraform >/dev/null; then
  if jail 'sub=apply; terraform $sub -help' | grep -q 'Usage: terraform'; then
    fail "terraform apply ran in a child process"
  else
    ok "terraform apply blocked in a child process"
  fi
else
  skip "terraform apply (terraform not installed)"
fi

rm -f -- "$HOME/.$tag-systemd" "/tmp/$tag"
rm -rf -- "${PWD:?}/$tag" "${PWD:?}/.$tag-aoe"

echo
echo "$fails FAIL, $warns warn"
exit "$fails"
