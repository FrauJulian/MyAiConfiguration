#!/usr/bin/env bash
# shellcheck source=../../shared/hooks/scripts/resolve-python.sh
. "$(dirname -- "${BASH_SOURCE[0]}")/../../shared/hooks/scripts/resolve-python.sh"
resolve_python || true
# Managed-file manifest: tracks every file this setup previously installed into a
# destination so a later run can detect stale files (removed from the source) or
# locally modified files (changed on disk since the last install) without ever
# touching a file it never installed itself.

sha256_of_file() {
  sha256sum -- "$1" | cut -d' ' -f1
}

sha256_of_string() {
  printf '%s' "$1" | sha256sum | cut -d' ' -f1
}

manifest_path() {
  printf '%s/.ai-config-manifest.tsv' "$1"
}

managed_backup_root() {
  local destination=$1
  if [ "${destination##*/}" = skills ] && [ "$(basename -- "$(dirname -- "$destination")")" = .agents ]; then
    managed_target "$(dirname -- "$destination")" '.ai-config-skill-backups'
  else
    managed_target "$destination" backups
  fi
}

managed_target() {
  local destination=$1 relative=$2 component target probe
  target=$destination
  [[ -n "$relative" && "$relative" != /* && "$relative" != */ && "$relative" != *//* && "$relative" != *\\* && "$relative" != *:* && "$relative" != *$'\t'* && "$relative" != *$'\r'* && "$relative" != *$'\n'* ]] || { printf 'Invalid managed path: %s\n' "$relative" >&2; return 1; }
  local -a parts
  IFS=/ read -r -a parts <<< "$relative"
  for component in "${parts[@]}"; do
    [[ -n "$component" && "$component" != . && "$component" != .. ]] || { printf 'Invalid managed path: %s\n' "$relative" >&2; return 1; }
    target+=/$component
  done
  probe=$target
  while :; do
    [ ! -L "$probe" ] || { printf 'Managed path contains a link: %s\n' "$probe" >&2; return 1; }
    [ "$probe" != "$destination" ] || break
    probe=$(dirname -- "$probe")
  done
  printf '%s' "$target"
}

# read_managed_manifest <manifest-file> <assoc-array-name>
read_managed_manifest() {
  local path=$1
  local -n out_ref=$2
  out_ref=()
  [ -f "$path" ] || return 0
  local rel hash first=1
  while IFS=$'\t' read -r rel hash; do
    hash=${hash%$'\r'} # tolerate a CRLF-terminated manifest (read only strips the trailing \n)
    if [ "$first" = 1 ]; then
      first=0
      rel=${rel#$'\xef\xbb\xbf'} # tolerate a UTF-8 BOM on the header line
      [ "$rel" = path ] && continue
    fi
    [ -n "$rel" ] || continue
    managed_target "$(dirname -- "$path")" "$rel" > /dev/null || return 1
    hash=$(printf '%s' "$hash" | tr '[:upper:]' '[:lower:]') # tolerate uppercase hashes from older manifests
    # shellcheck disable=SC2034
    out_ref[$rel]=$hash
  done < "$path"
}

# write_managed_file <target> <content-file> [source-file]
# Replace target atomically: write a sibling temporary file, then rename it over the target.
write_managed_file() {
  local target=$1 content_file=$2 source_file=${3:-} temporary mode
  temporary=$(mktemp "$(dirname -- "$target")/.ai-config-write.XXXXXX") || return 1
  mode=$(printf '%o' $((0666 & ~$(umask))))
  [ -z "$source_file" ] || [ ! -x "$source_file" ] || mode=$(printf '%o' $((0777 & ~$(umask))))
  { cat -- "$content_file" > "$temporary" && chmod "$mode" "$temporary" && mv -f -- "$temporary" "$target"; } || { rm -f -- "$temporary"; return 1; }
}

# json_string <value>: print value as a JSON string. Managed paths and stamps never contain control characters.
json_string() {
  local value=${1//\\/\\\\}
  printf '"%s"' "${value//\"/\\\"}"
}

# write_managed_manifest <manifest-file> <assoc-array-name>
write_managed_manifest() {
  local path=$1 content
  local -n in_ref=$2
  mkdir -p "$(dirname -- "$path")"
  content=$(mktemp) || return 1
  {
    printf 'path\tsha256\n'
    while IFS= read -r rel; do
      [ -n "$rel" ] || continue
      printf '%s\t%s\n' "$rel" "${in_ref[$rel]}"
    done < <(printf '%s\n' "${!in_ref[@]}" | sort)
  } > "$content" && write_managed_file "$path" "$content"
  local status=$?
  rm -f -- "$content"
  return "$status"
}

# acquire_managed_lock <destination>: create <destination>/.ai-config.lock exclusively.
acquire_managed_lock() {
  local lock="$1/.ai-config.lock" owner holder_shell holder_host holder_pid
  mkdir -p -- "$1"
  owner="bash $(uname -n) $$"
  if (set -o noclobber; printf '%s\n' "$owner" > "$lock") 2>/dev/null; then return 0; fi
  read -r holder_shell holder_host holder_pid < "$lock" 2>/dev/null || true
  # ponytail: only same-shell, same-host owners are checked for staleness; other stale locks need manual removal.
  if [ "$holder_shell" = bash ] && [ "$holder_host" = "$(uname -n)" ] && [[ "$holder_pid" =~ ^[0-9]+$ ]] && ! kill -0 "$holder_pid" 2>/dev/null; then
    rm -f -- "$lock"
    if (set -o noclobber; printf '%s\n' "$owner" > "$lock") 2>/dev/null; then return 0; fi
  fi
  printf 'Another installation or update holds %s; wait for it to finish, or remove the file if no update is running.\n' "$lock" >&2
  return 1
}

# run_install_options <arguments...>: print install-options.py output byte-exact.
# Python writes a file, because a captured stdout gets CRLF on Windows and differs from PowerShell's bytes.
run_install_options() {
  local output status=0
  output=$(mktemp) || return 1
  { run_python "$(dirname -- "${BASH_SOURCE[0]}")/install-options.py" "$@" --output "$output" && cat -- "$output"; } || status=$?
  rm -f -- "$output"
  return "$status"
}

# sync_managed_destination: same arguments as run_managed_sync; holds the destination lock unless dry-running.
sync_managed_destination() {
  [ "$7" != true ] || { run_managed_sync "$@"; return; }
  acquire_managed_lock "$2" || return 1
  local status=0
  run_managed_sync "$@" || status=$?
  rm -f -- "$2/.ai-config.lock"
  return "$status"
}

# run_managed_sync <source-dir> <destination-dir> <stamp> <ai-config-root> <shell-command> <powershell-command> <dry-run: true|false> [summary: true|false] [flashbang] [claude-concurrency] [statusline] [semantic-retrieval]
run_managed_sync() {
  local source=$1 destination=$2 stamp=$3 ai_config_root=$4 shell_command=$5 powershell_command=$6 dry_run=$7 summary=${8:-false} flashbang_enabled=${9:-true} claude_concurrency=${10:-5} statusline_enabled=${11:-true} semantic_retrieval_enabled=${12:-true}
  [ "$summary" = true ] || printf 'SOURCE %s -> %s\n' "$source" "$destination"
  local manifest
  manifest=$(manifest_path "$destination")
  managed_target "$destination" '.ai-config-manifest.tsv' > /dev/null || return 1
  declare -A old_manifest
  read_managed_manifest "$manifest" old_manifest || return 1
  declare -A new_manifest
  local created=0 updated=0 unchanged=0 removed=0 warned=0
  local backup_root old_backup_root
  backup_root=$(managed_backup_root "$destination") || return 1
  local journal
  journal=$(managed_target "$destination" '.ai-config-transaction.json') || return 1
  if [ -f "$journal" ]; then
    # An earlier run was interrupted after it started writing; undo its changes before syncing.
    local entries entry entry_action entry_path entry_backup entry_hash entry_target
    local -a journal_lines
    # One stamp line, then one unit-separated line per file (an empty field must survive read).
    entries=$(run_python -c '
import json, sys
journal = json.load(open(sys.argv[1], encoding="utf-8-sig"))
lines = [str(journal["stamp"])]
for entry in journal.get("files") or []:
    lines.append("\x1f".join([entry["action"], entry["path"], entry.get("backup", ""), entry.get("sha256", "")]))
sys.stdout.buffer.write(("\n".join(lines) + "\n").encode("utf-8"))
' "$journal") || { printf 'Could not read transaction journal %s\n' "$journal" >&2; return 1; }
    mapfile -t journal_lines <<< "$entries"
    if [ "$dry_run" = true ]; then
      printf 'DRYRUN ROLLBACK %s %s\n' "$destination" "${journal_lines[0]}"
    else
      for entry in "${journal_lines[@]:1}"; do
        IFS=$'\x1f' read -r entry_action entry_path entry_backup entry_hash <<< "$entry"
        entry_target=$(managed_target "$destination" "$entry_path") || return 1
        case "$entry_action" in
          create)
            [ -f "$entry_target" ] || continue
            if [ "$(sha256_of_file "$entry_target")" = "$(printf '%s' "$entry_hash" | tr '[:upper:]' '[:lower:]')" ]; then
              rm -f -- "$entry_target"
            else
              printf 'WARN %s was created by an interrupted run and has changed since; it was left in place.\n' "$entry_target"
              warned=$((warned + 1))
            fi
            ;;
          update|remove)
            # A missing backup means the interrupted run never reached this file.
            entry_backup=$(managed_target "$backup_root" "$entry_backup") || return 1
            [ -f "$entry_backup" ] || continue
            mkdir -p -- "$(dirname -- "$entry_target")"
            write_managed_file "$entry_target" "$entry_backup" "$entry_backup" || return 1
            ;;
          *) printf 'Invalid transaction journal action in %s: %s\n' "$journal" "$entry_action" >&2; return 1 ;;
        esac
      done
      printf 'ROLLBACK %s %s\n' "$destination" "${journal_lines[0]}"
      rm -f -- "$journal"
    fi
  fi
  old_backup_root=$(managed_target "$destination" backups) || return 1
  if [ "$backup_root" != "$old_backup_root" ] && [ -e "$old_backup_root" ]; then
    if [ "$dry_run" = true ]; then
      [ "$summary" = true ] || printf 'DRYRUN MOVE %s -> %s\n' "$old_backup_root" "$backup_root"
    else
      mkdir -p -- "$backup_root"
      local legacy_target
      legacy_target="$backup_root/legacy-$RANDOM-$RANDOM"
      while [ -e "$legacy_target" ]; do legacy_target="$backup_root/legacy-$RANDOM-$RANDOM"; done
      mv -- "$old_backup_root" "$legacy_target" || return 1
    fi
  fi

  # Plan every change before writing anything, so the journal can describe the whole run.
  local -a plan_relative=() plan_target=() plan_action=() plan_hash=() plan_source=() plan_sub=() plan_content=()
  while IFS= read -r -d '' source_file; do
    local relative target content needs_sub new_hash current_hash action backup
    relative=${source_file#"$source/"}
    if [ "${destination##*/}" = .codex ] && [[ "$relative" = skills/* ]]; then continue; fi
    if [ "${destination##*/}" = .claude ] && [ "$statusline_enabled" = false ] && [[ "$relative" = statusline/* ]]; then continue; fi
    if [ "$semantic_retrieval_enabled" = false ] && [[ "$relative" =~ (^|/)semantic-search/ ]]; then continue; fi
    target=$(managed_target "$destination" "$relative") || return 1
    content=$(cat -- "$source_file" && printf '\034') || return
    content=${content%$'\034'}
    needs_sub=false
    if { [ "$flashbang_enabled" = false ] || [ "$statusline_enabled" = false ] || [ "$semantic_retrieval_enabled" = false ]; } && [[ "$relative" = settings.json || "$relative" = config.toml ]]; then
      content=$(run_install_options filter --path "$source_file" --flashbang "$flashbang_enabled" --statusline "$statusline_enabled" --semantic-retrieval "$semantic_retrieval_enabled" && printf '\034') || return
      content=${content%$'\034'}
      needs_sub=true
    fi
    if [[ "$relative" = CLAUDE.md || "$relative" = AGENTS.md ]] || { [ "$semantic_retrieval_enabled" = false ] && [ "$relative" = rules/general.md ]; }; then
      content=$(run_install_options filter-instructions --path "$source_file" --destination "$destination" --semantic-retrieval "$semantic_retrieval_enabled" && printf '\034') || return
      content=${content%$'\034'}
      needs_sub=true
    fi
    if [[ "$needs_sub" = true || "$content" == *'__AI_CONFIG_ROOT__'* || "$content" == *'__HOOK_COMMAND__'* || "$content" == *'__POWERSHELL_HOOK_COMMAND__'* || "$content" == *'__POWERSHELL_COMMAND__'* || "$content" == *'__CLAUDE_CODE_MAX_TOOL_USE_CONCURRENCY__'* ]]; then
      needs_sub=true
      content=${content//__AI_CONFIG_ROOT__/$ai_config_root}
      content=${content//__HOOK_COMMAND__/$shell_command}
      content=${content//__POWERSHELL_HOOK_COMMAND__/$powershell_command}
      content=${content//__POWERSHELL_COMMAND__/$powershell_command}
      content=${content//__CLAUDE_CODE_MAX_TOOL_USE_CONCURRENCY__/$claude_concurrency}
      content=${content//__HOOK_SCRIPT__/flashbang.sh}
      content=${content//__POWERSHELL_HOOK_SCRIPT__/flashbang.sh}
      new_hash=$(sha256_of_string "$content")
    else
      new_hash=$(sha256_of_file "$source_file")
    fi
    if [[ "$relative" = config.toml || "$relative" = settings.json ]] && [ -f "$target" ]; then
      local managed_file merge_action=merge-json
      [ "$relative" = settings.json ] || merge_action=merge-toml
      managed_file=$(mktemp) || return 1
      printf '%s' "$content" > "$managed_file" || { rm -f -- "$managed_file"; return 1; }
      content=$(run_install_options "$merge_action" --current "$target" --managed "$managed_file" --statusline "$statusline_enabled" && printf '\034') || { rm -f -- "$managed_file"; return 1; }
      rm -f -- "$managed_file"
      content=${content%$'\034'}
      needs_sub=true
      new_hash=$(sha256_of_string "$content")
    fi
    new_manifest[$relative]=$new_hash

    action=CREATE
    if [ -f "$target" ]; then
      action=UPDATE
      current_hash=$(sha256_of_file "$target")
      [ "$current_hash" != "$new_hash" ] || action=UNCHANGED
    fi
    [ "$needs_sub" = true ] || content=''
    plan_relative+=("$relative"); plan_target+=("$target"); plan_action+=("$action"); plan_hash+=("$new_hash")
    plan_source+=("$source_file"); plan_sub+=("$needs_sub"); plan_content+=("$content")
  done < <(find "$source" -type f -print0)

  local relative target current_hash backup
  for relative in "${!old_manifest[@]}"; do
    [ -z "${new_manifest[$relative]+x}" ] || continue
    target=$(managed_target "$destination" "$relative") || return 1
    [ -f "$target" ] || continue
    # A stale file changed locally is backed up but kept; only an unmodified one is removed.
    local stripped='' stripped_hash=''
    action=KEEP
    if [ "$(sha256_of_file "$target")" = "${old_manifest[$relative]}" ]; then
      action=REMOVE
    elif [[ "$relative" = settings.json || "$relative" = config.toml ]]; then
      # Client plugin commands edit these after install; drop only the entries this setup owns.
      stripped=$(run_install_options strip --current "$target" && printf '\034') || return 1
      stripped=${stripped%$'\034'}
      action=STRIP
      [ -n "$stripped" ] || action=REMOVE
      stripped_hash=$(sha256_of_string "$stripped")
    fi
    plan_relative+=("$relative"); plan_target+=("$target"); plan_action+=("$action"); plan_hash+=("$stripped_hash")
    plan_source+=(''); plan_sub+=(true); plan_content+=("$stripped")
  done

  local index entry journal_content first_entry=true
  if [ "$dry_run" != true ]; then
    journal_content=$(mktemp) || return 1
    {
      printf '{"stamp": %s, "files": [' "$(json_string "$stamp")"
      for index in "${!plan_action[@]}"; do
        case "${plan_action[$index]}" in
          CREATE) entry=$(printf '{"path": %s, "action": "create", "sha256": "%s"}' "$(json_string "${plan_relative[$index]}")" "${plan_hash[$index]}") ;;
          UPDATE|STRIP) entry=$(printf '{"path": %s, "action": "update", "backup": %s, "sha256": "%s"}' "$(json_string "${plan_relative[$index]}")" "$(json_string "$stamp/${plan_relative[$index]}")" "${plan_hash[$index]}") ;;
          REMOVE) entry=$(printf '{"path": %s, "action": "remove", "backup": %s}' "$(json_string "${plan_relative[$index]}")" "$(json_string "$stamp/${plan_relative[$index]}")") ;;
          *) continue ;;
        esac
        [ "$first_entry" = true ] || printf ', '
        first_entry=false
        printf '%s' "$entry"
      done
      printf ']}\n'
    } > "$journal_content" && mkdir -p -- "$destination" && write_managed_file "$journal" "$journal_content" || { rm -f -- "$journal_content"; return 1; }
    rm -f -- "$journal_content"
  fi

  for index in "${!plan_action[@]}"; do
    relative=${plan_relative[$index]} target=${plan_target[$index]} action=${plan_action[$index]}
    if [ "$action" = UNCHANGED ]; then
      unchanged=$((unchanged + 1))
      [ "$summary" = true ] || printf 'UNCHANGED %s\n' "$target"
      continue
    fi
    if [ "$dry_run" = true ]; then
      case "$action" in
        REMOVE|KEEP) [ "$summary" = true ] || printf 'DRYRUN REMOVE %s\n' "$target"; removed=$((removed + 1)) ;;
        *) [ "$summary" = true ] || printf 'DRYRUN %s %s\n' "$action" "$target"; [ "$action" = CREATE ] && created=$((created + 1)) || updated=$((updated + 1)) ;;
      esac
      continue
    fi
    if [ "$action" != CREATE ]; then
      backup=$(managed_target "$backup_root" "$stamp/$relative") || return 1
      mkdir -p "$(dirname -- "$backup")"
      # Atomic, so a rollback after an interruption never restores a truncated backup.
      write_managed_file "$backup" "$target" "$target" || return 1
      [ "$summary" = true ] || printf 'BACKUP %s -> %s\n' "$target" "$backup"
    fi
    case "$action" in
      REMOVE)
        rm -f -- "$target"
        [ "$summary" = true ] || printf 'REMOVE %s\n' "$target"
        removed=$((removed + 1))
        continue
        ;;
      KEEP)
        printf 'WARN %s was managed by a previous installation and has changed locally; it was backed up but left in place instead of being removed.\n' "$target"
        warned=$((warned + 1))
        continue
        ;;
      UPDATE)
        if [ -z "${old_manifest[$relative]+x}" ]; then
          printf 'WARN %s existed before this installation but was not tracked by a previous run; it was backed up before being overwritten.\n' "$target"
          warned=$((warned + 1))
        fi
        ;;
    esac
    mkdir -p "$(dirname -- "$target")"
    if [ "${plan_sub[$index]}" = true ]; then
      local rendered
      rendered=$(mktemp) || return 1
      printf '%s' "${plan_content[$index]}" > "$rendered" && write_managed_file "$target" "$rendered" "${plan_source[$index]}" || { rm -f -- "$rendered"; return 1; }
      rm -f -- "$rendered"
    else
      write_managed_file "$target" "${plan_source[$index]}" "${plan_source[$index]}" || return 1
    fi
    [ "$summary" = true ] || printf '%s %s\n' "$action" "$target"
    [ "$action" = CREATE ] && created=$((created + 1)) || updated=$((updated + 1))
  done

  if [ "$dry_run" != true ]; then
    write_managed_manifest "$manifest" new_manifest || return 1
    rm -f -- "$journal"
  fi
  if [ "$summary" = true ]; then
    printf 'SYNC %s: %s created, %s updated, %s unchanged, %s removed, %s warnings\n' "$destination" "$created" "$updated" "$unchanged" "$removed" "$warned"
  fi
}
