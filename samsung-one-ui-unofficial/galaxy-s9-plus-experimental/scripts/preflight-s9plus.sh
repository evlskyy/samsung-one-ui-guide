#!/usr/bin/env bash
# Galaxy S9+ experimental preflight (star2lte / Exynos 9810). READ-ONLY.
# Prints LANJUT-Riset or STOP. It never unlocks, flashes, or patches.
set -uo pipefail

for arg in "$@"; do
  case "$arg" in
    --apply|--execute|--flash|--unlock|--install)
      echo "[refused] This preflight has no apply/flash/unlock mode." >&2
      echo "Experimental S9+ work in this repo is documentation and checks only." >&2
      echo "Read TEST-CHECKLIST.md and the current upstream docs first." >&2
      exit 2 ;;
  esac
done

echo "Galaxy S9+ EXPERIMENTAL preflight — read-only, nothing will be changed."
echo

if ! command -v adb >/dev/null 2>&1; then
  echo "STOP — adb not found. Install Android platform-tools, then re-run."
  exit 1
fi

STATE="$(adb devices | awk '$2=="device" {print $2; exit}')"
if [ "$STATE" != "device" ]; then
  echo "STOP — no authorized device over ADB."
  exit 1
fi

prop() { adb shell getprop "$1" 2>/dev/null | tr -d '\r' || true; }
MODEL="$(prop ro.product.model)"
PRODUCT="$(prop ro.product.name)"
DEVICE="$(prop ro.product.device)"
PLATFORM="$(prop ro.board.platform)"
BUILD="$(prop ro.build.display.id)"
ANDROID="$(prop ro.build.version.release)"
PATCH="$(prop ro.build.version.security_patch)"
VBSTATE="$(prop ro.boot.vbmeta.device_state)"
LOCKED="$(prop ro.boot.flash.locked)"

echo "model:    $MODEL"
echo "product:  $PRODUCT"
echo "device:   $DEVICE"
echo "platform: $PLATFORM"
echo "build:    $BUILD"
echo "android:  $ANDROID  security_patch: $PATCH"
echo "vbmeta device_state: $VBSTATE  flash.locked: $LOCKED"
echo

BATTERY="$(adb shell dumpsys battery 2>/dev/null | awk -F: '/level/ {gsub(/ /,"",$2); print $2; exit}')"
[ -n "${BATTERY:-}" ] && echo "battery:  ${BATTERY}%"
echo

# --- Model gate -------------------------------------------------------------
case "$MODEL" in
  SM-G965F|SM-G965F/DS|SM-G965FD|SM-G965N)
    echo "[ok] Model is an Exynos S9+ candidate (SM-G965F/FD/N family)."
    ;;
  SM-G965U*|SM-G965W*|SM-G9650*)
    echo "STOP — Snapdragon S9+ variant detected ($MODEL)."
    echo "The Exynos star2lte experimental track does not support it."
    exit 1
    ;;
  *)
    echo "STOP — model '$MODEL' is not a supported Galaxy S9+ model for this track."
    echo "Supported candidates: SM-G965F, SM-G965F/DS, SM-G965FD, SM-G965N."
    exit 1
    ;;
esac

# --- Soft warnings (do not turn into a pass by themselves) ------------------
if [ -n "$PLATFORM" ] && [ "$PLATFORM" != "exynos9810" ]; then
  echo "[warn] ro.board.platform='$PLATFORM' (expected exynos9810). Verify SoC manually before any experiment."
fi

if [ "$VBSTATE" != "locked" ] && [ -n "$VBSTATE" ]; then
  echo "[warn] Bootloader is not reporting 'locked' (vbmeta=$VBSTATE). Knox/Samsung Pay guarantees no longer apply."
else
  echo "[info] Bootloader reports locked. Any future unlock trips Knox permanently on Samsung devices."
fi

if [ -n "${BATTERY:-}" ] && [ "$BATTERY" -lt 50 ] 2>/dev/null; then
  echo "[warn] Battery at ${BATTERY}% — charge to at least 50% before any long-running experiment."
fi

echo
echo "LANJUT-Riset — model matches the Exynos star2lte candidate list."
echo "This is permission to read TEST-CHECKLIST.md, not permission to flash."
echo "Back up files + EFS/modem, verify stock rollback, and re-check upstream"
echo "docs on the day. There is no apply mode in this script."
