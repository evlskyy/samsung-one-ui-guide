#!/usr/bin/env bash
# Read-only check of a local Unofficial UN1CA 9810 clone.
# Usage: ./check-upstream-repo.sh /path/to/clone
set -uo pipefail

EXPECTED_REMOTE="https://github.com/Eend15/Unofficial-Un1ca-9810.git"
EXPECTED_REMOTE_ALT="https://github.com/Eend15/Unofficial-Un1ca-9810"

for arg in "$@"; do
  case "$arg" in
    --pull|--build|--apply|--execute|--flash)
      echo "[refused] This checker is read-only; it never pulls, builds, or flashes." >&2
      exit 2 ;;
  esac
done

DIR="${1:-}"
if [ -z "$DIR" ] || [ ! -d "$DIR/.git" ]; then
  echo "Usage: $0 /path/to/Unofficial-Un1ca-9810-clone"
  echo "STOP — argument is not a git working tree."
  exit 1
fi

cd "$DIR" || exit 1
REMOTE="$(git remote get-url origin 2>/dev/null || true)"
BRANCH="$(git branch --show-current 2>/dev/null || true)"
HEAD="$(git rev-parse --short HEAD 2>/dev/null || true)"
DIRTY=""
if [ -n "$(git status --porcelain 2>/dev/null)" ]; then DIRTY="yes (uncommitted changes present)"; else DIRTY="clean"; fi

echo "Upstream clone check (read-only)"
echo "path:   $DIR"
echo "remote: ${REMOTE:-<none>}"
echo "branch: ${BRANCH:-<detached/unknown>}"
echo "HEAD:   ${HEAD:-<unknown>}"
echo "worktree: $DIRTY"
echo

case "$REMOTE" in
  "$EXPECTED_REMOTE"|"$EXPECTED_REMOTE_ALT")
    echo "[ok] origin matches the tracked upstream repo." ;;
  *)
    echo "STOP — origin is not the tracked upstream:"
    echo "  expected: $EXPECTED_REMOTE"
    echo "  found:    ${REMOTE:-<none>}"
    exit 1 ;;
esac

case "$BRANCH" in
  Android-16)
    echo "Branch Android-16 = One UI 8.0 / Android 16 (donor Galaxy S22)."
    echo "This is the line a previous One UI 8 experimental install most plausibly came from —"
    echo "but plausibility is not provenance. Do not claim a past install came from here"
    echo "without the exact file/build name." ;;
  Seventeen)
    echo "Branch Seventeen = One UI 9.0 / Android 17 QPR1 (donor Galaxy S24 FE)."
    echo "Upstream marks this bring-up as work in progress; check docs/ONEUI9-TODO.md"
    echo "in that tree for open items before any experiment." ;;
  Qpr2)
    echo "Branch Qpr2 = reserved for possible future Android 16 QPR2 work. Not a rescue target." ;;
  *)
    echo "[warn] Branch is neither Android-16 nor Seventeen. Verify you built from the intended line." ;;
esac

echo
echo "Reminder: this checker changes nothing. Build/flash decisions follow the"
echo "upstream README of the chosen branch on the day, after stock-baseline checks."
