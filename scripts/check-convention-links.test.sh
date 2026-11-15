#!/usr/bin/env bash
# Tests for check-convention-links.sh.
#
# Each case builds a throwaway conventions dir + workspace, runs the checker against it,
# and asserts on exit code and output. Run: scripts/check-convention-links.test.sh

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="$SCRIPT_DIR/check-convention-links.sh"

PASSED=0
FAILED=0

fail() {
  printf '  FAIL: %s\n' "$1"
  FAILED=$((FAILED + 1))
}

pass() {
  PASSED=$((PASSED + 1))
}

# Builds a minimal conventions dir in $1 with two real convention files.
make_conventions_dir() {
  local dir="$1"
  mkdir -p "$dir/companies"
  printf '# Core\n' >"$dir/CONVENTIONS_CORE.md"
  printf '# Readme\n' >"$dir/README.md"
  printf '# Git\n' >"$dir/git-conventions.md"
  printf '# Testing\n' >"$dir/testing-conventions.md"
  printf '# Template\n' >"$dir/companies/_template.md"
}

run_case() {
  local name="$1" expected_status="$2" body="$3" expected_substring="${4:-}"
  local tmp conventions workspace out status
  tmp="$(mktemp -d)"
  conventions="$tmp/ai-building-conventions"
  workspace="$tmp"
  make_conventions_dir "$conventions"
  printf '%s\n' "$body" >"$conventions/coding-conventions.md"

  out="$("$CHECKER" "$conventions" "$workspace" 2>&1)"
  status=$?

  printf '%s\n' "$name"
  # A clean exit is not enough: a crashed grep inside the classifier reads as "not a link"
  # and skips the check silently, so an all-clear can mean "nothing was examined".
  if printf '%s' "$out" | grep -qE 'invalid option|usage: grep|command not found'; then
    fail "checker emitted a tool error, so its all-clear proves nothing. Output:
$out"
  elif [ "$status" -ne "$expected_status" ]; then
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

# --- Bare backticked convention filenames inside the repo -----------------------------

run_case "resolves a correct bare reference" 0 \
  'Branching rules live in `git-conventions.md`.'

run_case "flags a renamed-away convention file" 1 \
  'See `branching-conventions.md` for detail.' \
  'branching-conventions.md'

run_case "flags a wrong-case reference macOS would open anyway" 1 \
  'See `Git-Conventions.md` for detail.' \
  'Git-Conventions.md'

run_case "ignores an illustrative filename that is not a convention file" 0 \
  'A repo with both `data-privacy.md` and `DATA_PRIVACY.md` reads as unmaintained.'

run_case "ignores an unbackticked mention" 0 \
  'The file branching-conventions.md does not exist but is not a link.'

run_case "flags a wrong-separator reference to a non-conventions doc" 1 \
  'Start at `CONVENTIONS-CORE.md`.' \
  'CONVENTIONS-CORE.md'

run_case "resolves a bare reference to a doc in a subdirectory" 0 \
  'Copy `_template.md` into the company repo.'

# --- Path references from elsewhere in the workspace ----------------------------------

run_path_case() {
  local name="$1" expected_status="$2" line="$3" expected_substring="${4:-}"
  local tmp conventions workspace out status
  tmp="$(mktemp -d)"
  conventions="$tmp/ai-building-conventions"
  workspace="$tmp"
  make_conventions_dir "$conventions"
  mkdir -p "$workspace/some-project"
  printf '%s\n' "$line" >"$workspace/some-project/CLAUDE.md"

  out="$("$CHECKER" "$conventions" "$workspace" 2>&1)"
  status=$?

  printf '%s\n' "$name"
  # A clean exit is not enough: a crashed grep inside the classifier reads as "not a link"
  # and skips the check silently, so an all-clear can mean "nothing was examined".
  if printf '%s' "$out" | grep -qE 'invalid option|usage: grep|command not found'; then
    fail "checker emitted a tool error, so its all-clear proves nothing. Output:
$out"
  elif [ "$status" -ne "$expected_status" ]; then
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

run_path_case "resolves an absolute import path" 0 \
  '@/somewhere/ai-building-conventions/CONVENTIONS_CORE.md'

run_path_case "flags a wrong-case import path" 1 \
  '@/somewhere/ai-building-conventions/conventions_core.md' \
  'conventions_core.md'

run_path_case "flags an import path to a file that does not exist" 1 \
  '@/somewhere/ai-building-conventions/CONVENTIONS.md' \
  'CONVENTIONS.md'

run_path_case "resolves a nested path reference" 0 \
  'Copy `ai-building-conventions/companies/_template.md` into the company repo.'

# --- Ticket prose is skipped (0018) ---------------------------------------------------
#
# A ticket quotes paths as evidence — a file it will create, a mutation it ran — not as
# references, so a `.tickets/` directory is skipped by name in both passes. Only that
# directory: a file or directory merely containing the word `tickets` is still checked.

# $1 names the case; $2 the expected exit; $3 the fixture-relative path of the only file
# carrying a reference; $4 its content; $5 a substring the output must contain.
run_placed_case() {
  local name="$1" expected_status="$2" placed_rel="$3" body="$4" expected_substring="${5:-}"
  local tmp conventions out status
  tmp="$(mktemp -d)"
  conventions="$tmp/ai-building-conventions"
  make_conventions_dir "$conventions"
  mkdir -p "$(dirname "$tmp/$placed_rel")"
  printf '%s\n' "$body" >"$tmp/$placed_rel"

  out="$("$CHECKER" "$conventions" "$tmp" 2>&1)"
  status=$?

  printf '%s\n' "$name"
  if printf '%s' "$out" | grep -qE 'invalid option|usage: grep|command not found'; then
    fail "checker emitted a tool error, so its all-clear proves nothing. Output:
$out"
  elif [ "$status" -ne "$expected_status" ]; then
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

run_placed_case "skips a broken bare reference in the conventions dir's .tickets/" 0 \
  'ai-building-conventions/.tickets/items/0001-x.md' \
  'A mutation renamed it to `no-such-conventions.md`.'

run_placed_case "skips a broken path reference in a workspace repo's .tickets/" 0 \
  'some-project/.tickets/items/0001-x.md' \
  'The mutation pointed at ai-building-conventions/NO_SUCH.md.'

run_placed_case "still flags a bare reference in a file merely named for tickets" 1 \
  'ai-building-conventions/tickets-notes.md' \
  'A mutation renamed it to `no-such-conventions.md`.' \
  'no-such-conventions.md'

run_placed_case "still flags a path reference under a directory named tickets" 1 \
  'some-project/tickets/CLAUDE.md' \
  '@/somewhere/ai-building-conventions/NO_SUCH.md' \
  'NO_SUCH.md'

# --- Refusing when the check cannot run (0017) ----------------------------------------
#
# An all-clear over files the scan never read, or over a workspace it never entered, says
# "every link resolves" about references nobody examined.

assert_refusal() {
  local name="$1" status="$2" out="$3" expected_substring="$4"
  printf '%s\n' "$name"
  if [ "$status" -ne 2 ]; then
    fail "expected exit 2, got $status. Output:
$out"
  elif ! printf '%s' "$out" | grep -qF "$expected_substring"; then
    fail "expected output to contain '$expected_substring'. Output:
$out"
  else
    pass
  fi
}

run_missing_workspace_case() {
  local tmp conventions out status
  tmp="$(mktemp -d)"
  conventions="$tmp/ai-building-conventions"
  make_conventions_dir "$conventions"

  out="$("$CHECKER" "$conventions" "$tmp/no-such-workspace" 2>&1)"
  status=$?

  assert_refusal "refuses a workspace dir that does not exist" "$status" "$out" \
    'workspace dir not found'
  rm -rf "$tmp"
}

# $1 names the case; $2 is the fixture-relative path of the file made unreadable; $3 is
# the fixture-relative workspace to scan. A workspace that excludes the conventions dir
# keeps the path-reference pass away from the locked file, so the bare-filename pass is
# the only one that can refuse.
run_unreadable_case() {
  local name="$1" locked_rel="$2" workspace_rel="$3"
  local tmp conventions locked out status
  tmp="$(mktemp -d)"
  conventions="$tmp/ai-building-conventions"
  make_conventions_dir "$conventions"
  mkdir -p "$tmp/$workspace_rel"
  locked="$tmp/$locked_rel"
  mkdir -p "$(dirname "$locked")"
  printf 'See `ai-building-conventions/CONVENTIONS.md`.\n' >"$locked"
  chmod 000 "$locked"

  out="$("$CHECKER" "$conventions" "$tmp/$workspace_rel" 2>&1)"
  status=$?

  if [ -r "$locked" ]; then
    printf '%s\n' "$name"
    fail "fixture is still readable after chmod 000 (running as root?), so this case proves nothing"
  else
    assert_refusal "$name" "$status" "$out" 'could not scan'
  fi
  chmod 644 "$locked"
  rm -rf "$tmp"
}

run_missing_workspace_case
run_unreadable_case "refuses when a file in the conventions dir cannot be read" \
  'ai-building-conventions/locked.md' 'separate-workspace'
run_unreadable_case "refuses when a file in the workspace cannot be read" \
  'some-project/CLAUDE.md' '.'

# --- Reporting ------------------------------------------------------------------------

printf '\n%d passed, %d failed\n' "$PASSED" "$FAILED"
[ "$FAILED" -eq 0 ]
