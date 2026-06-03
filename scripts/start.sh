#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Start Ask DongFeng through Hermes.

Usage:
  scripts/start.sh [--cli] [--desktop] [--prompt TEXT]

Options:
  --desktop     Force Hermes Desktop.
  --cli         Force Hermes CLI chat.
  --prompt TEXT Start with a one-shot Ask DongFeng prompt.
EOF
}

mode="auto"
prompt=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --desktop)
      mode="desktop"
      ;;
    --cli)
      mode="cli"
      ;;
    --prompt)
      if [ "$#" -lt 2 ]; then
        echo "--prompt requires text" >&2
        exit 2
      fi
      prompt="$2"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

if ! command -v hermes >/dev/null 2>&1; then
  echo "Hermes CLI was not found. Run scripts/install.sh first." >&2
  exit 1
fi

if [ "$mode" = "desktop" ] || [ "$mode" = "auto" ]; then
  if hermes desktop --help >/dev/null 2>&1; then
    echo "Starting Hermes Desktop..."
    exec hermes desktop
  fi
  if [ "$mode" = "desktop" ]; then
    echo "Hermes Desktop command is unavailable in this Hermes install." >&2
    exit 1
  fi
fi

if [ -n "$prompt" ]; then
  exec hermes chat --skills ask-dongfeng -q "$prompt"
fi

exec hermes chat --skills ask-dongfeng

