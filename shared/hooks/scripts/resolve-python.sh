#!/usr/bin/env bash
# Resolves a working Python 3.11+ interpreter for Bash scripts and hooks.
# Source this file, then call resolve_python (sets the ai_python array) or run_python.
# Candidates are probed by running them, so the Windows Store "App execution alias" stub
# that Git Bash finds on PATH is rejected instead of being mistaken for Python.

ai_python=()

resolve_python() {
  [ "${#ai_python[@]}" -eq 0 ] || return 0
  local candidate
  for candidate in python3 python 'py -3'; do
    # shellcheck disable=SC2086 # 'py -3' is intentionally split into command and argument.
    command -v ${candidate%% *} >/dev/null 2>&1 || continue
    # shellcheck disable=SC2086
    if $candidate -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)' >/dev/null 2>&1 </dev/null; then
      read -r -a ai_python <<<"$candidate"
      return 0
    fi
  done
  return 1
}

python_missing_message() {
  printf '%s\n' 'Python 3.11 or newer was not found (tried python3, python, py -3). A Windows Store app execution alias does not count; install Python, or disable the python/python3 aliases under Settings > Apps > Advanced app settings > App execution aliases.'
}

python_display() {
  printf '%s' "${ai_python[*]}"
}

run_python() {
  resolve_python || { python_missing_message >&2; return 127; }
  "${ai_python[@]}" "$@"
}
