#!/usr/bin/env bash
# Opens the upstream issue of an enhancement on kobotoolbox/kobo-helm-chart, then its PR from
# icrc:feature/<name>, the PR body referencing the issue (ICRC.md, "Contributing an enhancement").
# Run after pushing feature/<name> to icrc. Needs gh, authenticated for the ICRC GitHub account.
#
# Usage: scripts/open-upstream-pr.sh <name> <issue title> <PR title> <issue body file> <PR body file>
#   <PR body file> may contain #ISSUE, replaced by the number of the new issue.
set -euo pipefail

readonly REPO=kobotoolbox/kobo-helm-chart

usage() {
  echo "Usage: $0 <name> <issue title> <PR title> <issue body file> <PR body file>" >&2
  return 0
}

open_upstream_pr() {
  local name="$1" issue_title="$2" pr_title="$3" issue_body="$4" pr_body="$5"
  local issue_url issue_number body
  issue_url=$(gh issue create -R "$REPO" --title "$issue_title" --body-file "$issue_body")
  issue_number=${issue_url##*/}
  echo "Issue: $issue_url"
  body=$(sed "s/#ISSUE/#$issue_number/g" "$pr_body")
  gh pr create -R "$REPO" --base main --head "icrc:feature/$name" --title "$pr_title" --body "$body"
  return 0
}

main() {
  if [ "$#" -ne 5 ]; then
    usage
    return 1
  fi
  local name="$1" issue_title="$2" pr_title="$3" issue_body="$4" pr_body="$5"
  local file
  for file in "$issue_body" "$pr_body"; do
    if [ ! -r "$file" ]; then
      echo "Cannot read $file" >&2
      return 1
    fi
  done
  open_upstream_pr "$name" "$issue_title" "$pr_title" "$issue_body" "$pr_body"
  return 0
}

main "$@"
