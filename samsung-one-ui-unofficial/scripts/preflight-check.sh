#!/usr/bin/env bash
# Unofficial-route preflight gate (SM-A556E/DS). READ-ONLY by design.
# This script never unlocks, flashes, or patches anything. It exists so the
# experimental path stops early when the device/build does not match.
set -uo pipefail

for arg in "$@"; do
  case "$arg" in
    --apply|--execute|--flash|--unlock)
      echo "[refused] This research scaffold has no apply/flash/unlock mode." >&2
      echo "Unofficial work in this repo is documentation and preflight checks only" >&2
      echo "until a build is proven on a sacrificial device. See ../README.md." >&2
      exit 2 ;;
  esac
done

echo "UNOFFICIAL PREFLIGHT — read-only, nothing will be changed."
echo

if ! command -v adb >/dev/null 2>&1; then
  echo "[!] adb not found — install Android platform-tools, then re-run."
  exit 1
fi

STATE="$(adb devices | awk '$2=="device" {print $2; exit}')"
if [ "$STATE" != "device" ]; then
  echo "[!] No authorized device over ADB."
  exit 1
fi

prop() { adb shell getprop "$1" 2>/dev/null | tr -d '\r' || true; }
MODEL="$(prop ro.product.model)"
BUILD="$(prop ro.build.display.id)"

echo "model:  $MODEL"
echo "build:  $BUILD"
echo "patch:  $(prop ro.build.version.security_patch)"
echo "vbmeta: $(prop ro.boot.vbmeta.device_state) / flash.locked=$(prop ro.boot.flash.locked)"
echo

case "$MODEL" in
  *A556E*) echo "[ok] Model matches the SM-A556E family this project targets." ;;
  *) echo "[stop] Model does not match SM-A556E. Do not mix firmware across A556 variants."; exit 1 ;;
esac

case "$(prop ro.boot.vbmeta.device_state)" in
  locked|"") echo "[info] Bootloader reports locked. Unlocking Samsung bootloaders trips Knox irreversibly." ;;
  *) echo "[warn] Bootloader state is not 'locked' — official Samsung Pay / Secure Folder guarantees no longer apply." ;;
esac

echo
echo "Gate result: documentation/preflight only."
echo "Before ANY unofficial experiment, complete RESEARCH-CHECKLIST.md in full,"
echo "on a sacrificial device with a verified backup. There is no one-click patch here."
