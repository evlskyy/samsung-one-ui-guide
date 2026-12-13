#!/usr/bin/env bash
# Read-only sanity check for a Samsung stock firmware package (S9+ rescue).
# Parses file NAMES only. Downloads nothing, flashes nothing.
#
# Usage:
#   EXPECTED_MODEL=SM-G965F CURRENT_BIT=7 \
#     ./check-stock-package.sh /path/to/firmware-dir-or-files...
# --model SM-G965F may be used instead of EXPECTED_MODEL.
set -uo pipefail

EXPECTED_MODEL="${EXPECTED_MODEL:-}"
CURRENT_BIT="${CURRENT_BIT:-}"

for arg in "$@"; do
  case "$arg" in
    --apply|--execute|--flash|--unlock|--odin)
      echo "[refused] This checker never flashes. Use Odin manually only after all checks pass." >&2
      exit 2 ;;
    --model=*)
      EXPECTED_MODEL="${arg#--model=}" ;;
    --model)
      : ;; # value is consumed by the normalisation loop below
  esac
done

# Handle the two-word "--model SM-G965F" form.
ARGS=()
expect_value=0
for arg in "$@"; do
  if [ "$expect_value" -eq 1 ]; then EXPECTED_MODEL="$arg"; expect_value=0; continue; fi
  case "$arg" in
    --model) expect_value=1 ;;
    --model=*) ;;
    --apply|--execute|--flash|--unlock|--odin) ;;
    *) ARGS+=("$arg") ;;
  esac
done

[ -n "$EXPECTED_MODEL" ] || { echo "[error] expected model not set. Use --model SM-G965F (exact model from the phone/box)." >&2; exit 2; }
[ "${#ARGS[@]}" -gt 0 ] || { echo "[error] no firmware files/directory given." >&2; exit 2; }

EXPECTED_TOKEN="${EXPECTED_MODEL#SM-}"
EXPECTED_TOKEN="${EXPECTED_TOKEN%%/*}"

# Expand directories to firmware-looking files.
FILES=()
for a in "${ARGS[@]}"; do
  if [ -d "$a" ]; then
    while IFS= read -r f; do FILES+=("$f"); done < <(find "$a" -maxdepth 2 -type f \( -name '*.tar' -o -name '*.tar.md5' -o -name '*.zip' \) | sort)
  else
    FILES+=("$a")
  fi
done
[ "${#FILES[@]}" -gt 0 ] || { echo "STOP — no .tar/.tar.md5/.zip firmware files found."; exit 1; }

echo "Stock-package check (read-only)"
echo "expected model token: $EXPECTED_TOKEN"
[ -n "$CURRENT_BIT" ] && echo "current bootloader bit: $CURRENT_BIT"
echo

HAVE_BL=0; HAVE_AP=0; HAVE_CP=0; HAVE_CSC=0
STOP=0
MAX_BIT=0

for f in "${FILES[@]}"; do
  base="$(basename "$f")"
  kind="other"; model=""; bit=""

  case "$base" in
    BL_*) kind="BL"; HAVE_BL=1 ;;
    AP_*) kind="AP"; HAVE_AP=1 ;;
    CP_*) kind="CP"; HAVE_CP=1 ;;
    CSC_*|HOME_CSC_*|CSC_HOME*) kind="CSC"; HAVE_CSC=1 ;;
  esac

  if [[ "$base" =~ (G965FD|G965F|G965N|G965U1|G965U|G965W|G9650) ]]; then
    model="${BASH_REMATCH[1]}"
  fi
  # PDA-like build inside names such as G965FXXU7DTJA or CSC_OMC_OXM_...:
  # binary/bootloader bit is the digit after the U/S in the build segment.
  if [[ "$base" =~ [A-Z]{2}(U|S)([0-9]) ]]; then
    bit="${BASH_REMATCH[2]}"
  fi

  printf '%-14s model=%-8s bit=%s  %s\n' "$kind" "${model:-?}" "${bit:-?}" "$base"

  if [ -n "$model" ]; then
    case "$EXPECTED_TOKEN" in
      G965F)
        # G965F firmware family also covers dual-SIM G965FD phones.
        if [ "$model" != "G965F" ] && [ "$model" != "G965FD" ]; then
          echo "STOP — file model $model does not match expected $EXPECTED_TOKEN ($base)"; STOP=1
        fi ;;
      *)
        if [ "$model" != "$EXPECTED_TOKEN" ]; then
          echo "STOP — file model $model does not match expected $EXPECTED_TOKEN ($base)"; STOP=1
        fi ;;
    esac
  fi

  if [ -n "$bit" ] && [ "$bit" -gt "$MAX_BIT" ] 2>/dev/null; then MAX_BIT="$bit"; fi
done

echo
if [ "$STOP" -eq 1 ]; then
  echo "STOP — model mismatch. Do not flash this package on this phone."
  exit 1
fi

if [ -n "$CURRENT_BIT" ] && [ "$MAX_BIT" -gt 0 ] && [ "$MAX_BIT" -lt "$CURRENT_BIT" ] 2>/dev/null; then
  echo "STOP — package bit $MAX_BIT is LOWER than current bit $CURRENT_BIT. Downgrading bootloader bits is refused by Samsung devices."
  exit 1
fi

if [ "$HAVE_BL" -eq 1 ] && [ "$HAVE_AP" -eq 1 ] && [ "$HAVE_CP" -eq 1 ] && [ "$HAVE_CSC" -eq 1 ]; then
  echo "READY-TO-VERIFY-MANUALLY — BL/AP/CP/CSC files present, model tokens match"
  [ -n "$CURRENT_BIT" ] && echo "and parsed bit ($MAX_BIT) is not below current bit ($CURRENT_BIT)."
  echo "This is not a flash clearance: still confirm exact CSC, file integrity/md5,"
  echo "and the Odin slot mapping (BL/AP/CP/CSC) yourself before any manual flashing."
  exit 0
fi

echo "STOP — incomplete package (need BL + AP + CP + CSC/HOME_CSC)."
echo "missing: BL=$HAVE_BL AP=$HAVE_AP CP=$HAVE_CP CSC=$HAVE_CSC"
exit 1
