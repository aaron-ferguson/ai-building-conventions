#!/usr/bin/env bash
# Tests for check-gitignore-essentials.sh.
#
# Each case builds a throwaway project directory, runs the checker against it, and asserts
# on exit code and output. Run: scripts/check-gitignore-essentials.test.sh

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="$SCRIPT_DIR/check-gitignore-essentials.sh"

PASSED=0
FAILED=0

fail() {
  printf '  FAIL: %s\n' "$1"
  FAILED=$((FAILED + 1))
}

pass() {
  PASSED=$((PASSED + 1))
}

# Every essential, written exactly as git-conventions.md lists it.
ALL_EXACT='node_modules/
dist/
build/
.env
.env.*
coverage/
.DS_Store
*.log'

# assert_result <name> <expected_status> <out> <status> [substring...]
assert_result() {
  local name="$1" expected_status="$2" out="$3" status="$4"
  shift 4
  printf '%s\n' "$name"
  if [ "$status" -ne "$expected_status" ]; then
    fail "expected exit $expected_status, got $status. Output:
$out"
    return
  fi
  local needle
  for needle in "$@"; do
    if ! printf '%s' "$out" | grep -qF -- "$needle"; then
      fail "expected output to contain '$needle'. Output:
$out"
      return
    fi
  done
  pass
}

# run_case <name> <expected_status> <gitignore body> [substring...]
run_case() {
  local name="$1" expected_status="$2" body="$3"
  shift 3
  local tmp out status
  tmp="$(mktemp -d)"
  printf '%s\n' "$body" >"$tmp/.gitignore"
  out="$("$CHECKER" "$tmp" 2>&1)"
  status=$?
  assert_result "$name" "$expected_status" "$out" "$status" "$@"
  rm -rf "$tmp"
}

# --- AC1: a missing essential is named, exit non-zero, citing the convention -------------

run_case "names .env when it is missing" 1 \
  "$(printf '%s\n' "$ALL_EXACT" | grep -vx '\.env')" \
  'missing: .env' 'git-conventions.md'

# .env.* does not match .env itself — the essentials are distinct entries.
run_case "does not count .env.* as covering .env" 1 \
  "$(printf '%s\n' "$ALL_EXACT" | grep -vx '\.env')" \
  'missing: .env'

run_case "a commented-out entry does not count" 1 \
  "$(printf '%s\n' "$ALL_EXACT" | sed 's/^\.DS_Store$/# .DS_Store/')" \
  'missing: .DS_Store'

run_case "a later negation un-covers an essential" 1 \
  "$ALL_EXACT
!.env" \
  'missing: .env'

# --- AC2: covered by exact or by wildcard patterns -> exit 0 -----------------------------

run_case "passes when every essential is listed exactly" 0 "$ALL_EXACT" 'All 8'

run_case "passes when essentials are covered by equivalent or wider patterns" 0 \
  'node_modules
/dist/
build
.env*
coverage
**/.DS_Store
**/*.log' \
  'All 8'

# --- AC3 / FR4: no .gitignore at all -> every essential reported missing -----------------

no_gitignore_case() {
  local tmp out status
  tmp="$(mktemp -d)"
  out="$("$CHECKER" "$tmp" 2>&1)"
  status=$?
  assert_result "reports every essential missing when there is no .gitignore" 1 "$out" "$status" \
    'no .gitignore' \
    'missing: node_modules/' 'missing: dist/' 'missing: build/' 'missing: .env' \
    'missing: .env.*' 'missing: coverage/' 'missing: .DS_Store' 'missing: *.log' \
    '8 of 8'
  rm -rf "$tmp"
}
no_gitignore_case

# --- FR1: the project dir defaults to . --------------------------------------------------

default_dir_case() {
  local tmp out status
  tmp="$(mktemp -d)"
  printf '%s\n' "$ALL_EXACT" >"$tmp/.gitignore"
  out="$(cd "$tmp" && "$CHECKER" 2>&1)"
  status=$?
  assert_result "defaults to the current directory" 0 "$out" "$status" 'All 8'
  rm -rf "$tmp"
}
default_dir_case

# --- Fails closed: a check that cannot run blocks rather than allows ---------------------

missing_dir_case() {
  local tmp out status
  tmp="$(mktemp -d)"
  out="$("$CHECKER" "$tmp/does-not-exist" 2>&1)"
  status=$?
  assert_result "refuses with exit 2 when the project dir does not exist" 2 "$out" "$status" \
    'not found'
  rm -rf "$tmp"
}
missing_dir_case

no_list_case() {
  local tmp conv out status
  tmp="$(mktemp -d)"
  conv="$(mktemp -d)"
  printf '%s\n' "$ALL_EXACT" >"$tmp/.gitignore"
  printf '# Git Conventions\n\nNo essentials section here.\n' >"$conv/git-conventions.md"
  out="$("$CHECKER" "$tmp" "$conv" 2>&1)"
  status=$?
  assert_result "refuses with exit 2 when the Essentials list cannot be read" 2 "$out" "$status" \
    '.gitignore Essentials'
  rm -rf "$tmp" "$conv"
}
no_list_case

# The list is read from git-conventions.md, not restated in the script: a list given in a
# different conventions file is the one checked.
custom_list_case() {
  local tmp conv out status
  tmp="$(mktemp -d)"
  conv="$(mktemp -d)"
  printf 'vendor/\n' >"$tmp/.gitignore"
  printf '## .gitignore Essentials\n\nEvery project should ignore at minimum:\n```\nvendor/\n*.tmp\n```\n' \
    >"$conv/git-conventions.md"
  out="$("$CHECKER" "$tmp" "$conv" 2>&1)"
  status=$?
  assert_result "checks the list git-conventions.md states" 1 "$out" "$status" \
    'missing: *.tmp' '1 of 2'
  rm -rf "$tmp" "$conv"
}
custom_list_case

printf '\n%d passed, %d failed\n' "$PASSED" "$FAILED"
[ "$FAILED" -eq 0 ]
