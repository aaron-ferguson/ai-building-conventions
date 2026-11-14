#!/usr/bin/env bash
# Tests for check-commit-identity.sh.
#
# Each case builds a throwaway git repo, commits under a chosen identity, runs the
# checker against it, and asserts on exit code and output. Run:
# scripts/check-commit-identity.test.sh

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="$SCRIPT_DIR/check-commit-identity.sh"

PASSED=0
FAILED=0

fail() {
  printf '  FAIL: %s\n' "$1"
  FAILED=$((FAILED + 1))
}

pass() {
  PASSED=$((PASSED + 1))
}

# Builds a throwaway repo in $1, committing one file under the given author/committer
# email (both set the same way, since either field alone being disallowed must be caught).
make_repo_with_identity() {
  local dir="$1" email="$2"
  git init -q "$dir"
  git -C "$dir" config user.name "Fixture Author"
  git -C "$dir" config user.email "$email"
  git -C "$dir" config commit.gpgsign false
  printf 'fixture\n' >"$dir/file.txt"
  git -C "$dir" add file.txt
  git -C "$dir" commit -q -m "Fixture commit"
}

run_case() {
  local name="$1" expected_status="$2" email="$3" expect_sha_in_output="$4"
  local tmp out status sha
  tmp="$(mktemp -d)"
  make_repo_with_identity "$tmp" "$email"
  sha="$(git -C "$tmp" rev-parse HEAD)"

  out="$("$CHECKER" "$tmp" 2>&1)"
  status=$?

  printf '%s\n' "$name"
  if [ "$status" -ne "$expected_status" ]; then
    fail "expected exit $expected_status, got $status. Output:
$out"
  elif [ "$expect_sha_in_output" = "yes" ] && ! printf '%s' "$out" | grep -qF "$sha"; then
    fail "expected output to contain the offending SHA $sha. Output:
$out"
  else
    pass
  fi
  rm -rf "$tmp"
}

run_case "flags a commit whose author/committer email is on a disallowed domain" 1 \
  "someone@disallowed.example" "yes"

run_case "passes a commit whose author/committer email is on an allowed domain" 0 \
  "aaron@newheights.coach" "no"

# Baseline cases: a baseline lists SHAs of already-published violations. Those are reported
# but do not fail; anything else still does.
# The optional fifth argument is the fixture commit's email; it defaults to a violation.
run_baseline_case() {
  local name="$1" expected_status="$2" baseline_mode="$3" expect_text="$4"
  local email="${5:-someone@disallowed.example}"
  local tmp out status sha baseline
  tmp="$(mktemp -d)"
  make_repo_with_identity "$tmp" "$email"
  sha="$(git -C "$tmp" rev-parse HEAD)"
  baseline="$tmp.baseline"
  case "$baseline_mode" in
    covers-head) printf '%s\n' "$sha" >"$baseline" ;;
    covers-other) printf '%s\n' "0000000000000000000000000000000000000000" >"$baseline" ;;
    missing) baseline="$tmp.does-not-exist" ;;
  esac

  out="$(COMMIT_IDENTITY_BASELINE="$baseline" "$CHECKER" "$tmp" 2>&1)"
  status=$?

  printf '%s\n' "$name"
  if [ "$status" -ne "$expected_status" ]; then
    fail "expected exit $expected_status, got $status. Output:
$out"
  elif ! printf '%s' "$out" | grep -qF "$expect_text"; then
    fail "expected output to contain '$expect_text'. Output:
$out"
  else
    pass
  fi
  rm -rf "$tmp" "$tmp.baseline"
}

run_baseline_case "reports but does not fail a violation listed in the baseline" 0 covers-head "known"

run_baseline_case "still fails a violation that is not in the baseline" 1 covers-other "not on an allowed domain"

run_baseline_case "reports a baseline entry that no longer matches any violation as stale" 1 covers-other "stale"

# The case above exits 1 because its HEAD is itself a non-baselined violation, so it stays
# green whether or not a stale entry fails on its own. This one has no violation at all:
# only the stale entry can decide its exit code.
run_baseline_case "does not fail on a stale baseline entry alone" 0 covers-other \
  "stale baseline entry" "aaron@newheights.coach"

run_baseline_case "fails loudly when the baseline file cannot be read" 2 missing "baseline"

# The shipped baseline exists to keep a corporate address out of this public repo, so it
# must not publish one itself: after the checker's own stripping (comments, whitespace,
# blank lines) every line is a full lowercase SHA and nothing else.
assert_shipped_baseline_holds_shas_only() {
  local baseline="$SCRIPT_DIR/commit-identity-baseline.txt" bad
  printf '%s\n' "shipped baseline holds 40-character lowercase SHAs only"
  if [ ! -r "$baseline" ]; then
    fail "shipped baseline not readable: $baseline"
    return
  fi
  bad="$(sed -e 's/#.*//' -e 's/[[:space:]]//g' "$baseline" | grep -v '^$' | grep -vxE '[0-9a-f]{40}')"
  if [ -n "$bad" ]; then
    fail "baseline lines that are not a SHA:
$bad"
  else
    pass
  fi
}

assert_shipped_baseline_holds_shas_only

printf '\n%d passed, %d failed\n' "$PASSED" "$FAILED"
[ "$FAILED" -eq 0 ]
