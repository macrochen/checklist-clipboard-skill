#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATE="$SKILL_DIR/templates/input-checklist.md"
COPY_SCRIPT="$SCRIPT_DIR/copy_input_checklist.sh"

if [[ ! -f "$TEMPLATE" ]]; then
  echo "Template not found: $TEMPLATE" >&2
  exit 1
fi

copy_status=0
copy_output=""
if [[ -x "$COPY_SCRIPT" ]]; then
  if copy_output="$($COPY_SCRIPT 2>&1)"; then
    copy_status=0
  else
    copy_status=$?
  fi
else
  copy_output="Copy script not executable: $COPY_SCRIPT"
  copy_status=3
fi

printf '=== COPY STATUS ===\n'
if [[ $copy_status -eq 0 ]]; then
  printf '%s\n' "$copy_output"
else
  printf 'Copy failed (exit %s): %s\n' "$copy_status" "$copy_output"
fi

printf '\n=== TEMPLATE PATH ===\n%s\n' "$TEMPLATE"
printf '\n=== TEMPLATE CONTENT START ===\n'
cat "$TEMPLATE"
printf '\n=== TEMPLATE CONTENT END ===\n'

exit 0
