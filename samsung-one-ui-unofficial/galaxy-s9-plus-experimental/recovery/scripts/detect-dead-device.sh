#!/usr/bin/env bash
# Read-only USB/ADB detection for a dead Galaxy S9+ (Linux/macOS oriented).
# It classifies what the computer can see. It never flashes or sends commands
# that change the device (no reboot, no fastboot, no Odin).
set -uo pipefail

for arg in "$@"; do
  case "$arg" in
    --apply|--execute|--flash|--unlock|--reboot|--install)
      echo "[refused] This detector is read-only and has no flashing mode." >&2
      exit 2 ;;
  esac
done

echo "Galaxy S9+ rescue detector — read-only"
echo "=================================================="
echo

ADB_STATE="none"
ADB_SERIAL=""
MODEL=""
if command -v adb >/dev/null 2>&1; then
  echo "== adb devices =="
  adb devices -l 2>/dev/null || true
  read -r ADB_SERIAL ADB_STATE <<<"$(adb devices 2>/dev/null | awk '$2!="" && $1!="List" {print $1, $2; exit}')"
  ADB_SERIAL="${ADB_SERIAL:-}"
  ADB_STATE="${ADB_STATE:-none}"
  if [ "$ADB_STATE" = "device" ]; then
    MODEL="$(adb shell getprop ro.product.model 2>/dev/null | tr -d '\r')"
  fi
else
  echo "== adb devices == (adb not installed)"
fi
echo

USB_HINT=""
echo "== USB enumeration =="
if command -v lsusb >/dev/null 2>&1; then
  lsusb 2>/dev/null || true
  if lsusb 2>/dev/null | grep -qiE '04e8|Samsung'; then
    USB_HINT="samsung"
  fi
elif command -v system_profiler >/dev/null 2>&1; then
  system_profiler SPUSBDataType 2>/dev/null | grep -iE 'Samsung|04e8' || true
  if system_profiler SPUSBDataType 2>/dev/null | grep -qiE 'Samsung|0x04e8'; then
    USB_HINT="samsung"
  fi
else
  echo "(lsusb/system_profiler unavailable on this OS — on Windows use Device Manager)"
fi
echo

echo "== classification =="
if [ "$ADB_STATE" = "device" ]; then
  echo "CLASS: ADB_ONLINE"
  echo "model: ${MODEL:-unknown}"
  echo "Meaning: Android is alive and ADB-authorized. This is NOT a dead-boot case."
  echo "Next: stop rescue flashing. Use preflight-s9plus.sh / normal diagnostics."
  exit 0
fi

if [ -n "$USB_HINT" ]; then
  echo "CLASS: USB_ENUMERATED"
  echo "Meaning: the computer sees a Samsung USB device even though ADB is not online."
  echo "Typical causes: Download Mode, charging/bootloader state, or unauthorized ADB."
  echo "Next: look at the phone screen. If Download Mode (blue warning) is shown,"
  echo "software rescue with matching stock firmware (Odin on Windows) may be possible."
  echo "Run check-stock-package.sh on the exact model/CSC/bit before flashing anything."
  exit 0
fi

if [ "$ADB_STATE" = "unauthorized" ] || [ "$ADB_STATE" = "offline" ]; then
  echo "CLASS: ADB_${ADB_STATE}"
  echo "Meaning: USB/ADB plumbing exists but the session is not usable."
  echo "Next: unlock the phone screen and accept the ADB prompt if it boots;"
  echo "otherwise treat USB enumeration + on-screen state as the source of truth."
  exit 1
fi

echo "CLASS: NO_USB_DETECTED"
echo "Meaning: no authorized ADB device and no Samsung USB enumeration were seen."
echo "Next (in order): force-restart (Volume Down + Power until logo/vibration),"
echo "charge 30 minutes with a known-good cable/charger on a direct USB port,"
echo "re-run this detector after each attempt, then try Download Mode"
echo "(Volume Down + Bixby + Power). If still nothing, see README.md:"
echo "a phone with no USB enumeration and no screen is a hard-brick/hardware case."
exit 1
