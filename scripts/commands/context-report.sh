#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
# shellcheck source=../../shared/hooks/scripts/resolve-python.sh
. "$root/shared/hooks/scripts/resolve-python.sh"
resolve_python || { python_missing_message >&2; exit 127; }
run_python "$root/scripts/benchmarks/context.py" "$@"
