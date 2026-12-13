#!/usr/bin/env bash
# Terminal backup for Galaxy A55 (SM-A556E/DS): user media + device inventory.
# Safe by default: without --execute it only prints the plan (dry-run).
# 'adb backup' is intentionally NOT used: it is deprecated on modern Android
# and silent about apps that refuse backup.
set -euo pipefail

MODE="dry-run"
DEST=""
ALLOW_OTHER=0

for arg in "$@"; do
  case "$arg" in
    --execute) MODE="execute" ;;
    --dry-run) MODE="dry-run" ;;
    --allow-other-model) ALLOW_OTHER=1 ;;
    backup-*) DEST="$arg" ;;
    -h|--help)
      echo "Usage: $0 [--dry-run|--execute] [--allow-other-model] [backup-YYYYMMDD-HHMMSS]"
      echo "Default is dry-run. --execute pulls media folders over ADB."
      exit 0 ;;
    *) echo "[error] unknown argument: $arg" >&2; exit 2 ;;
  esac
done

STAMP="$(date +%Y%m%d-%H%M%S)"
DEST="${DEST:-backup-$STAMP}"
FOLDERS=(
  /sdcard/DCIM
  /sdcard/Pictures
  /sdcard/Download
  /sdcard/Documents
  /sdcard/Music
  /sdcard/Movies
)

echo "Galaxy A55 terminal backup"
echo "  mode:        $MODE"
echo "  destination: $DEST"
printf '  folders:'
printf ' %s' "${FOLDERS[@]}"
echo

if [ "$MODE" = "dry-run" ]; then
  echo
  echo "[dry-run] Planned commands:"
  echo "  adb devices -l"
  echo "  adb shell getprop ro.product.model"
  echo "  adb shell getprop ro.build.display.id"
  for f in "${FOLDERS[@]}"; do echo "  adb pull $f $DEST/$(basename "$f")"; done
  echo "  adb shell pm list packages -f > $DEST/packages.txt"
  echo "  # then sha256 checksums are written to $DEST/SHA256SUMS.txt"
  echo
  echo "[dry-run] Connect the phone, enable USB debugging, authorize this computer,"
  echo "then re-run with --execute. Nothing was pulled."
  exit 0
fi

command -v adb >/dev/null 2>&1 || { echo "[error] adb not found. Install Android platform-tools first." >&2; exit 1; }

DEVICE_LINE="$(adb devices | awk '$2=="device" {print $1; exit}')"
[ -n "$DEVICE_LINE" ] || { echo "[error] No authorized device. Run 'adb devices -l' and accept the prompt on the phone." >&2; exit 1; }

MODEL="$(adb shell getprop ro.product.model | tr -d '\r')"
case "$MODEL" in
  *A556E*) echo "[ok] device model: $MODEL" ;;
  *)
    echo "[error] unexpected model '$MODEL' (expected SM-A556E/DS)" >&2
    [ "$ALLOW_OTHER" -eq 1 ] || exit 1
    echo "[warn] continuing anyway because --allow-other-model was given" >&2 ;;
esac

mkdir -p "$DEST"
{
  echo "model=$(adb shell getprop ro.product.model | tr -d '\r')"
  echo "build=$(adb shell getprop ro.build.display.id | tr -d '\r')"
  echo "android=$(adb shell getprop ro.build.version.release | tr -d '\r')"
  echo "sdk=$(adb shell getprop ro.build.version.sdk | tr -d '\r')"
  echo "security_patch=$(adb shell getprop ro.build.version.security_patch | tr -d '\r')"
  echo "--- csc-like properties ---"
  adb shell getprop 2>/dev/null | grep -i csc || true
  echo "created=$(date -Iseconds 2>/dev/null || date)"
} > "$DEST/device-info.txt"

adb shell pm list packages -f > "$DEST/packages.txt" || true

for f in "${FOLDERS[@]}"; do
  target="$DEST/$(basename "$f")"
  mkdir -p "$target"
  echo "[pull] $f -> $target"
  adb pull "$f" "$target" || echo "[warn] skipped $f (missing or not readable over ADB)" >&2
done

if command -v sha256sum >/dev/null 2>&1; then
  (cd "$DEST" && find . -type f ! -name SHA256SUMS.txt -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS.txt)
elif command -v shasum >/dev/null 2>&1; then
  (cd "$DEST" && find . -type f ! -name SHA256SUMS.txt -print0 | sort -z | xargs -0 shasum -a 256 > SHA256SUMS.txt)
else
  echo "[warn] no sha256sum/shasum found; checksums skipped" >&2
fi

echo
echo "[done] backup in $DEST"
echo "Files: $(find "$DEST" -type f | wc -l | tr -d ' ')"
[ -f "$DEST/SHA256SUMS.txt" ] && echo "Verify later with: (cd $DEST && sha256sum -c SHA256SUMS.txt)"
echo
echo "Not covered by ADB pull: app-private data, SMS/MMS databases, authenticator"
echo "seeds, and chats inside apps. Use Smart Switch / Google One / in-app export"
echo "as a second backup layer. See ../README.md."
