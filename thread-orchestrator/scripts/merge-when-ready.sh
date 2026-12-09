#!/usr/bin/env bash
# Merge a PR as soon as its REQUIRED checks pass. Bot comments, preview
# deploys and non-required checks are ignored, so nobody has to watch the PR.
#
#   merge-when-ready.sh <pr> --checks "local-check" [--method squash|merge|rebase]
#                       [--admin] [--repo owner/name] [--timeout 3600] [--dry-run]
#
# Run it from the repo checkout (or pass --repo) with the Bash tool's
# run_in_background, then end the turn: you are re-invoked when it exits.
# Exit codes: 0 merged (or already merged), 1 a required check failed,
# 2 merge conflict, 3 PR closed, 4 timed out, 5 merge command failed, 64 usage.
#
# Required checks per repo (keep in the project's AGENTS.md):
#   ticket-lynx  local-check
#   shortlisted  check
#   AgriBid      Lint,Type check,Test,Build   (needs --admin: code-owner review is required)
set -uo pipefail

pr="" checks="" method="squash" admin="" repo_args=() timeout=3600 dry=0
while (($#)); do
  case "$1" in
    --checks) checks="$2"; shift 2 ;;
    --method) method="$2"; shift 2 ;;
    --admin) admin="--admin"; shift ;;
    --repo) repo_args=(--repo "$2"); shift 2 ;;
    --timeout) timeout="$2"; shift 2 ;;
    --dry-run) dry=1; shift ;;
    -*) echo "unknown flag $1" >&2; exit 64 ;;
    *) pr="$1"; shift ;;
  esac
done
[[ -n "$pr" && -n "$checks" ]] || { sed -n '2,8p' "$0" >&2; exit 64; }

IFS=',' read -r -a required <<<"$checks"
deadline=$((SECONDS + timeout))

while :; do
  head="$(gh pr view "$pr" "${repo_args[@]}" --json state,mergeStateStatus,headRefOid \
    --jq '.state + " " + .mergeStateStatus + " " + .headRefOid')" || { sleep 20; continue; }
  read -r state mstate sha <<<"$head"
  case "$state" in
    MERGED) echo "PR #$pr already merged."; exit 0 ;;
    CLOSED) echo "PR #$pr is closed."; exit 3 ;;
  esac
  if [[ "$mstate" == "DIRTY" ]]; then
    echo "PR #$pr has merge conflicts: merge origin/main into the branch first."; exit 2
  fi

  rollup="$(gh pr view "$pr" "${repo_args[@]}" --json statusCheckRollup \
    --jq '.statusCheckRollup[] | "\(.name // .context)\t\(.conclusion // .state // "")"')" || { sleep 20; continue; }

  pending=() failed=()
  for name in "${required[@]}"; do
    name="${name#"${name%%[![:space:]]*}"}"; name="${name%"${name##*[![:space:]]}"}"
    states="$(awk -F'\t' -v n="$name" '$1==n {print $2}' <<<"$rollup")"
    if [[ -z "$states" ]] || grep -qE '^(|PENDING|EXPECTED|QUEUED|IN_PROGRESS)$' <<<"$states"; then
      pending+=("$name")
    elif ! grep -qE '^(SUCCESS|NEUTRAL|SKIPPED)$' <<<"$states"; then
      failed+=("$name")
    fi
  done

  if ((${#failed[@]})); then
    echo "PR #$pr ${sha:0:7}: required check(s) failed: ${failed[*]}"; exit 1
  fi
  if ((${#pending[@]} == 0)); then
    echo "PR #$pr ${sha:0:7}: required checks passed (${checks})."
    if ((dry)); then echo "dry run: would run gh pr merge $pr --$method --delete-branch $admin"; exit 0; fi
    if gh pr merge "$pr" "${repo_args[@]}" "--$method" --delete-branch $admin; then
      echo "PR #$pr merged."; exit 0
    fi
    # A "cannot remove worktree" error after a successful merge is harmless.
    [[ "$(gh pr view "$pr" "${repo_args[@]}" --json state --jq .state)" == "MERGED" ]] && { echo "PR #$pr merged."; exit 0; }
    echo "PR #$pr: gh pr merge failed."; exit 5
  fi
  if ((SECONDS > deadline)); then
    echo "PR #$pr: timed out waiting for: ${pending[*]}"; exit 4
  fi
  sleep 20
done
