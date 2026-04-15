#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATE="$SKILL_DIR/templates/input-checklist.md"

if [[ ! -f "$TEMPLATE" ]]; then
  echo "Template not found: $TEMPLATE" >&2
  exit 1
fi

copy_with() {
  local cmd="$1"
  case "$cmd" in
    pbcopy)
      pbcopy < "$TEMPLATE"
      ;;
    wl-copy)
      wl-copy < "$TEMPLATE"
      ;;
    xclip)
      xclip -selection clipboard < "$TEMPLATE"
      ;;
    xsel)
      xsel --clipboard --input < "$TEMPLATE"
      ;;
    *)
      return 1
      ;;
  esac
}

for candidate in pbcopy wl-copy xclip xsel; do
  if command -v "$candidate" >/dev/null 2>&1; then
    copy_with "$candidate"
    echo "Copied checklist to clipboard via $candidate"
    echo "Source: $TEMPLATE"
    exit 0
  fi
done

echo "No clipboard command found. Checklist file is at: $TEMPLATE" >&2
exit 2
