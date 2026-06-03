#!/usr/bin/env bash
set -euo pipefail

check_only=0
if [ "${1:-}" = "--check-only" ]; then
  check_only=1
fi

hermes_home="${HERMES_HOME:-$HOME/.hermes}"
skill_home="$hermes_home/skills/software-development/ask-dongfeng"

failures=0

pass() {
  printf 'PASS: %s\n' "$1"
}

warn() {
  printf 'WARN: %s\n' "$1"
}

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  failures=$((failures + 1))
}

printf 'Ask DongFeng Agent doctor\n'
printf 'OS: %s\n' "$(uname -a)"
printf 'HERMES_HOME: %s\n' "$hermes_home"

if command -v hermes >/dev/null 2>&1; then
  pass "Hermes CLI found at $(command -v hermes)"
  hermes --version || warn "Hermes version command returned non-zero."
else
  fail "Hermes CLI was not found on PATH."
fi

if [ -d "$skill_home" ]; then
  pass "Ask DongFeng skill directory exists: $skill_home"
else
  fail "Ask DongFeng skill directory missing: $skill_home"
fi

if [ -f "$skill_home/SKILL.md" ]; then
  pass "SKILL.md exists."
else
  fail "SKILL.md missing."
fi

if command -v hermes >/dev/null 2>&1; then
  skills_output="$(hermes skills list --source local --enabled-only 2>/dev/null || true)"
  if printf '%s\n' "$skills_output" | grep -q "ask-dongfeng"; then
    pass "Hermes lists ask-dongfeng as an enabled local skill."
  else
    fail "Hermes did not list ask-dongfeng as an enabled local skill."
    printf '%s\n' "$skills_output"
  fi
fi

if command -v python3 >/dev/null 2>&1; then
  pass "python3 found."
elif command -v python >/dev/null 2>&1; then
  pass "python found."
else
  warn "Python not found. Validators may not run."
fi

if [ "$check_only" -eq 1 ]; then
  pass "Check-only mode completed."
fi

if [ "$failures" -gt 0 ]; then
  echo
  echo "Doctor found $failures failure(s)." >&2
  exit 1
fi

echo
echo "Doctor passed."

