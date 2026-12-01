#!/usr/bin/env bash
# Tests for check-machine-specifics.sh.
#
# Each case builds a throwaway directory, runs the checker against it, and asserts on
# exit code and output. Run: scripts/check-machine-specifics.test.sh

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="$SCRIPT_DIR/check-machine-specifics.sh"

PASSED=0
FAILED=0

fail() {
  printf '  FAIL: %s\n' "$1"
  FAILED=$((FAILED + 1))
}

pass() {
  PASSED=$((PASSED + 1))
}

# Root reads a chmod-000 file anyway, so as root the unreadable case runs the checker, and
# its readability probe, as an unprivileged user. Without that the case could only fail
# ("proves nothing") in any root container, and a suite that is always red there gets its
# reds waved through as "not mine".
as_reader() {
  if [ "$(id -u)" -eq 0 ] && command -v setpriv >/dev/null 2>&1; then
    setpriv --reuid=65534 --regid=65534 --clear-groups "$@"
  else
    "$@"
  fi
}

run_case() {
  local name="$1" expected_status="$2" body="$3" expected_substring="${4:-}"
  local tmp out status
  tmp="$(mktemp -d)"
  printf '%s\n' "$body" >"$tmp/doc.md"

  out="$("$CHECKER" "$tmp" 2>&1)"
  status=$?

  printf '%s\n' "$name"
  if [ "$status" -ne "$expected_status" ]; then
    fail "expected exit $expected_status, got $status. Output:
$out"
  elif [ -n "$expected_substring" ] && ! printf '%s' "$out" | grep -qF "$expected_substring"; then
    fail "expected output to contain '$expected_substring'. Output:
$out"
  else
    pass
  fi
  rm -rf "$tmp"
}

run_case "flags an absolute home path" 1 \
  'The file lives at /Users/someone/x on that machine.' \
  '/Users/someone/x'

run_case "flags a path under ~/.claude/plugins/" 1 \
  'Installed at `~/.claude/plugins/marketplaces/some-marketplace/github/`.' \
  '~/.claude/plugins/'

run_case "does not flag the documented settings paths" 0 \
  'Global settings live in `~/.claude/settings.json`; project overrides in `.claude/settings.local.json`.'

# The backlog's bug reports sometimes have to quote the path they complain about, so the
# backlog directory is skipped wherever it lives — `.tickets/` now, `.claude/` before it.
run_excluded_dir_case() {
  local dir="$1" tmp out status
  tmp="$(mktemp -d)"
  mkdir -p "$tmp/$dir/items"
  printf 'Seen at /Users/someone/x.\n' >"$tmp/$dir/items/0001-x.md"

  out="$("$CHECKER" "$tmp" 2>&1)"
  status=$?

  printf 'does not flag a file under %s/\n' "$dir"
  if [ "$status" -ne 0 ]; then
    fail "expected exit 0, got $status. Output:
$out"
  else
    pass
  fi
  rm -rf "$tmp"
}

run_excluded_dir_case ".tickets"
run_excluded_dir_case ".claude"

# A file the scan cannot read is a file it cannot vouch for, so the checker refuses
# rather than printing an all-clear over it (security-conventions.md, "A Security Control
# That Cannot Run Blocks"; 0017).
run_unreadable_case() {
  local tmp out status
  tmp="$(mktemp -d)"
  printf 'Clean prose.\n' >"$tmp/clean.md"
  printf 'Seen at /Users/someone/x.\n' >"$tmp/locked.md"
  chmod 000 "$tmp/locked.md"
  chmod 755 "$tmp"

  out="$(as_reader "$CHECKER" "$tmp" 2>&1)"
  status=$?

  printf 'refuses when a file cannot be read\n'
  if as_reader test -r "$tmp/locked.md"; then
    fail "fixture is still readable after chmod 000 (running as root?), so this case proves nothing"
  elif [ "$status" -ne 2 ]; then
    fail "expected exit 2, got $status. Output:
$out"
  elif ! printf '%s' "$out" | grep -qF 'could not scan'; then
    fail "expected output to contain 'could not scan'. Output:
$out"
  else
    pass
  fi
  chmod 644 "$tmp/locked.md"
  rm -rf "$tmp"
}

run_unreadable_case

printf '\n%d passed, %d failed\n' "$PASSED" "$FAILED"
[ "$FAILED" -eq 0 ]
