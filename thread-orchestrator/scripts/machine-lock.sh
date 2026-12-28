#!/usr/bin/env bash
# One heavy job at a time on this PC (load tests, full audits, e2e suites, builds
# used for measurement). Threads share the machine; in Dec 2026 a mobile audit
# blocked test runs in other worktrees for about 6 hours.
#
# Usage:
#   machine-lock.sh run [--wait 3600] [--label text] -- <command> [args...]
#       Wait for the lock (default up to 3600 s), run the command, release.
#       Exit 75 if the lock could not be taken in time; otherwise the command's exit code.
#   machine-lock.sh status     Print who holds the lock, or "free".
#   machine-lock.sh release    Force-release (only for a holder that is gone).
#
# A lock older than MACHINE_LOCK_STALE_S (default 10800 = 3 h) is treated as stale
# and taken over, so a crashed holder never blocks the machine for long.
set -u

dir="${MACHINE_LOCK_DIR:-$HOME/.t3/locks}/heavy-job.lock"
stale="${MACHINE_LOCK_STALE_S:-10800}"
mkdir -p "$(dirname "$dir")"

now() { date +%s; }

holder() { cat "$dir/info" 2>/dev/null || echo "(no info)"; }

lock_age() {
  local t
  t=$(sed -n 's/^since=//p' "$dir/info" 2>/dev/null)
  [[ -n "$t" ]] && echo $(( $(now) - t )) || echo 0
}

try_take() {
  if mkdir "$dir" 2>/dev/null; then
    printf 'since=%s\nhost=%s\npid=%s\ncwd=%s\nlabel=%s\n' \
      "$(now)" "$(hostname)" "$$" "$PWD" "$label" > "$dir/info"
    return 0
  fi
  if (( $(lock_age) > stale )); then
    echo "machine-lock: taking over stale lock: $(holder | tr '\n' ' ')" >&2
    rm -rf "$dir"
    try_take
    return $?
  fi
  return 1
}

cmd="${1:-}"; shift || true
case "$cmd" in
  status)
    if [[ -d "$dir" ]]; then echo "held ($(lock_age) s):"; holder; else echo free; fi ;;
  release)
    rm -rf "$dir"; echo released ;;
  run)
    wait_s=3600 label=""
    while [[ $# -gt 0 && "$1" != "--" ]]; do
      case "$1" in
        --wait) wait_s="$2"; shift 2 ;;
        --label) label="$2"; shift 2 ;;
        *) echo "unknown option $1" >&2; exit 2 ;;
      esac
    done
    [[ "${1:-}" == "--" ]] && shift
    [[ $# -gt 0 ]] || { echo "usage: machine-lock.sh run [--wait s] [--label t] -- cmd" >&2; exit 2; }
    [[ -n "$label" ]] || label="$*"
    deadline=$(( $(now) + wait_s )) announced=0
    until try_take; do
      if (( $(now) >= deadline )); then
        echo "machine-lock: still held after ${wait_s}s by:" >&2; holder >&2; exit 75
      fi
      if (( ! announced )); then echo "machine-lock: waiting for:" >&2; holder >&2; announced=1; fi
      sleep 15
    done
    trap 'rm -rf "$dir"' EXIT INT TERM
    "$@"
    exit $? ;;
  *)
    sed -n '2,16p' "$0"; exit 2 ;;
esac
