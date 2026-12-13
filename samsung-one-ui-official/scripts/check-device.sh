#!/usr/bin/env bash
# Read-only device inventory for Galaxy A55 (SM-A556E/DS). Changes nothing.
set -uo pipefail

command -v adb >/dev/null 2>&1 || { echo "[error] adb not found. Install Android platform-tools first." >&2; exit 1; }

echo "== adb devices =="
adb devices -l
STATE="$(adb devices | awk '$2=="device" {print $2; exit}')"
[ "$STATE" = "device" ] || { echo "[error] device not authorized/connected" >&2; exit 1; }

prop() { adb shell getprop "$1" 2>/dev/null | tr -d '\r' || true; }

echo
echo "== identity =="
echo "model:            $(prop ro.product.model)"
echo "product/device:   $(prop ro.product.name) / $(prop ro.product.device)"
echo "build display id: $(prop ro.build.display.id)"
echo "build fingerprint:$(prop ro.build.fingerprint)"
echo "android/sdk:      $(prop ro.build.version.release) (API $(prop ro.build.version.sdk))"
echo "security patch:   $(prop ro.build.version.security_patch)"
echo "oneui version:    $(prop ro.build.version.oneui || true)"

echo
echo "== csc-like properties (for firmware-region checks) =="
adb shell getprop 2>/dev/null | grep -i csc || echo "(none exposed)"

echo
echo "== verified boot (read-only) =="
echo "verifiedbootstate: $(prop ro.boot.verifiedbootstate)"
echo "vbmeta device state: $(prop ro.boot.vbmeta.device_state)"
echo "flash locked:      $(prop ro.boot.flash.locked)"

echo
echo "Compare ro.build.display.id and your CSC against tools/firmware_snapshot.json"
echo "before downloading any firmware. A matching model name alone is not enough."
