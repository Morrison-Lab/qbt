#!/usr/bin/env bash
# Apply branch rulesets from .github/rulesets/*.json to the current repo.
# Run after creating a new repo from this template, or after editing a
# ruleset definition. Idempotent: a ruleset whose `name` already exists on
# the repo is updated in place rather than duplicated.
# "protect-default-branch" is the shared base ruleset's name in
# Morrison-Lab/ai-config and counts as the same ruleset; a ruleset named like
# the example wins when both exist. Updating in place sends the example's
# whole body, so a matched protect-default-branch ruleset takes the example's
# name and rules.
#
# Before updating an existing ruleset, the script compares it with the file
# and prints a diff. It overwrites a live ruleset that differs only with
# --yes, because a whole-body PUT silently drops any rule or bypass that was
# added in the GitHub UI and never exported to the file
# (Morrison-Lab/rpt#228).
# Without --yes it changes nothing on a differing ruleset and exits 1.
#
# Requires: gh CLI authenticated with admin access to the repo, and jq.
# Usage:    .github/scripts/apply-rulesets.sh [--yes] [owner/repo]
#           Defaults to the gh-detected current repo.
set -euo pipefail

command -v jq >/dev/null 2>&1 || { echo "error: jq is required but not found" >&2; exit 1; }
command -v gh >/dev/null 2>&1 || { echo "error: gh is required but not found" >&2; exit 1; }

yes=false
repo=""
for arg in "$@"; do
  case "$arg" in
    --yes) yes=true ;;
    -*)
      echo "unknown option: $arg" >&2
      exit 2
      ;;
    *) repo="$arg" ;;
  esac
done
if [ -z "$repo" ]; then
  repo="$(gh repo view --json nameWithOwner -q .nameWithOwner)"
fi
ruleset_dir="$(cd "$(dirname "$0")/../rulesets" && pwd)"

shopt -s nullglob
files=("$ruleset_dir"/*.json)
if [ ${#files[@]} -eq 0 ]; then
  echo "no rulesets found in $ruleset_dir" >&2
  exit 0
fi

# The fields a ruleset update sends, in a stable order: rules sorted by type
# and bypass actors by type and id, so order alone never counts as a change.
# An OrganizationAdmin bypass is left out of the comparison because main.json
# omits it on purpose (see .github/rulesets/README.md).
normalize='{name, target, enforcement, conditions,
  rules: ((.rules // []) | sort_by(.type)),
  bypass_actors: ((.bypass_actors // [])
    | map(select(.actor_type != "OrganizationAdmin"))
    | sort_by(.actor_type, (.actor_id // 0)))}'

# Map of existing ruleset name -> id, so we can PUT updates instead of
# creating duplicates.
existing=$(gh api --paginate "repos/$repo/rulesets" | jq -s '[.[][] | {name, id}]')

held=0
for f in "${files[@]}"; do
  name=$(jq -r .name "$f")
  if [ -z "$name" ] || [ "$name" = "null" ]; then
    echo "skipping $f: missing .name field" >&2
    continue
  fi
  id=$(jq -r --arg n "$name" '(map(select(.name == $n)) + map(select(.name == "protect-default-branch"))) | .[0].id // empty' <<<"$existing")
  if [ -z "$id" ]; then
    echo "creating ruleset '$name' on $repo"
    gh api -X POST "repos/$repo/rulesets" --input "$f" >/dev/null
    continue
  fi

  live=$(gh api "repos/$repo/rulesets/$id" | jq -S "$normalize")
  want=$(jq -S "$normalize" "$f")
  if [ "$live" = "$want" ]; then
    echo "ruleset '$name' (id $id) on $repo already matches $(basename "$f")"
    continue
  fi

  echo "ruleset '$name' (id $id) on $repo differs from $(basename "$f"):"
  # diff exits 1 when the inputs differ, which is the case here.
  diff -u --label "live ($repo #$id)" --label "$(basename "$f")" \
    <(printf '%s\n' "$live") <(printf '%s\n' "$want") || true
  if [ "$yes" = true ]; then
    echo "updating ruleset '$name' (id $id) on $repo"
    gh api -X PUT "repos/$repo/rulesets/$id" --input "$f" >/dev/null
  else
    echo "not updated: re-run with --yes to replace the live ruleset with the file," >&2
    echo "or export the live ruleset into the file (see .github/rulesets/README.md)." >&2
    held=$((held + 1))
  fi
done

if [ "$held" -gt 0 ]; then
  echo "$held ruleset(s) left unchanged because they differ from the file." >&2
  exit 1
fi
echo "done."
