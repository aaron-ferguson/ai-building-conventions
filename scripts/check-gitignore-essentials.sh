#!/usr/bin/env bash
#
# Check a project's .gitignore against git-conventions.md's ".gitignore Essentials" list.
#
# The list is read from git-conventions.md at check time, never restated here, so the
# convention stays its one definition. Coverage is decided by git itself: each essential
# becomes a probe path in a scratch repository holding a copy of the project's .gitignore,
# and `git check-ignore` says whether that path is ignored. So `*.log` covers the `*.log`
# essential, `node_modules` (no slash) covers `node_modules/`, and a later `!.env` un-covers
# `.env` — the same answers git gives the project.
#
# A project with no .gitignore at all is reported as missing every essential: an absent
# file is a stronger failure than an incomplete one.
#
# Usage: scripts/check-gitignore-essentials.sh [project_dir] [conventions_dir]
#   project_dir      defaults to . (the current directory)
#   conventions_dir  defaults to this script's parent; must contain git-conventions.md
#
# Exits 0 when every essential is covered, 1 listing each one that is not, and 2 if the
# check cannot run — no project dir, no readable Essentials list, or no git.

set -uo pipefail

usage() {
  sed -n '3,21p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  usage
  exit 0
fi

readonly ESSENTIALS_HEADING='## .gitignore Essentials'
readonly PROBE_WORD='probe'

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project_dir="${1:-.}"
conventions_dir="${2:-$(dirname "$script_dir")}"
conventions_file="$conventions_dir/git-conventions.md"

refuse() {
  printf 'error: %s\n' "$1" >&2
  exit 2
}

[ -d "$project_dir" ] || refuse "project dir not found: $project_dir"
[ -r "$conventions_file" ] || refuse "cannot read $conventions_file"
command -v git >/dev/null 2>&1 || refuse "git is not installed — coverage is decided by git check-ignore"

# The first fenced block after the Essentials heading, one pattern per non-blank line.
read_essentials() {
  awk -v heading="$ESSENTIALS_HEADING" '
    $0 == heading { in_section = 1; next }
    in_section && /^## / { exit }
    in_section && /^```/ { if (in_block) exit; in_block = 1; next }
    in_block && NF { print }
  ' "$conventions_file"
}

essentials="$(read_essentials)"
[ -n "$essentials" ] ||
  refuse "no '$ESSENTIALS_HEADING' list found in $conventions_file — refusing to report the project clean"

# A concrete path the pattern must ignore: wildcards become a word, anchors are dropped.
probe_path_for() {
  local pattern="$1"
  pattern="${pattern#/}"
  pattern="${pattern#\*\*/}"
  pattern="${pattern%/}"
  printf '%s' "${pattern//\*/$PROBE_WORD}"
}

is_directory_pattern() {
  case "$1" in */) return 0 ;; *) return 1 ;; esac
}

scratch="$(mktemp -d)" || refuse "cannot create a scratch directory"
trap 'rm -rf "$scratch"' EXIT
git -C "$scratch" init -q || refuse "git init failed in $scratch"

gitignore="$project_dir/.gitignore"
has_gitignore=0
if [ -f "$gitignore" ]; then
  has_gitignore=1
  cp "$gitignore" "$scratch/.gitignore" || refuse "cannot read $gitignore"
fi

total=0
missing=()
while IFS= read -r essential; do
  total=$((total + 1))
  probe="$(probe_path_for "$essential")"
  if is_directory_pattern "$essential"; then
    mkdir -p "$scratch/$probe"
  else
    mkdir -p "$(dirname "$scratch/$probe")"
    touch "$scratch/$probe"
  fi
  # check-ignore: 0 ignored, 1 not ignored, 128 fatal. A fatal answer is not an all-clear.
  git -C "$scratch" check-ignore -q --no-index -- "$probe"
  case $? in
    0) ;;
    1) missing+=("$essential") ;;
    *) refuse "git check-ignore failed on probe '$probe'" ;;
  esac
done <<<"$essentials"

if [ "${#missing[@]}" -eq 0 ]; then
  printf 'All %d .gitignore essentials are covered.\n' "$total"
  exit 0
fi

[ "$has_gitignore" -eq 1 ] || printf 'no .gitignore in %s\n' "$project_dir"
for essential in "${missing[@]}"; do
  printf 'missing: %s\n' "$essential"
done
printf '\n%d of %d essentials not covered (git-conventions.md → ".gitignore Essentials").\n' \
  "${#missing[@]}" "$total" >&2
exit 1
