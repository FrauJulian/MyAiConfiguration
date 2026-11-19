#!/usr/bin/env bash
# Codex SessionStart hook: Codex adds plain stdout to the session context, so printing the installed
# Caveman skill makes caveman style always-on like the Claude plugin. CAVEMAN_DEFAULT_MODE=off disables it.
mode=$(printf '%s' "${CAVEMAN_DEFAULT_MODE:-caveman}" | tr '[:upper:]' '[:lower:]')
case "$mode" in off|manual) exit 0 ;; esac
skill="${HOME:-}/.agents/skills/caveman/SKILL.md"
[ -f "$skill" ] || exit 0
printf 'CAVEMAN MODE ACTIVE (mode: %s). Follow these rules for every response until the user says "stop caveman" or "normal mode".\n\n' "$mode"
awk 'NR == 1 && /^---/ { front = 1; next } front && /^---/ { front = 0; next } !front' "$skill" 2>/dev/null
exit 0
