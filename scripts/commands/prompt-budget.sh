#!/usr/bin/env bash
set -euo pipefail
summary=false
for arg in "$@"; do case "$arg" in --summary) summary=true;; *) printf 'Unknown argument: %s\n' "$arg" >&2; exit 1;; esac; done
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
# shellcheck source=../../shared/hooks/scripts/resolve-python.sh
. "$root/shared/hooks/scripts/resolve-python.sh"
resolve_python || true
budget_args=()
[ "$summary" = false ] || budget_args+=(--summary)
budget_status=0
run_python "$root/scripts/lib/prompt-budget.py" "${budget_args[@]}" || budget_status=$?
run_python "$root/scripts/lib/prompt-inventory.py" --home "${HOME:?HOME is required}"
exit "$budget_status"
