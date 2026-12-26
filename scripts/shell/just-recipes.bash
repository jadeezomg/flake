#!/usr/bin/env bash
set -euo pipefail

root="${1:-${FLAKE:-$(pwd)}}"
export FLAKE="$root"
export JUSTFILE="${JUSTFILE:-$root/Justfile}"

source "$root/scripts/shell/common.sh"

if ! command_exists jq; then
  echo "just-recipes: jq is required to filter recipes" >&2
  exit 1
fi

active_host="${JUST_ACTIVE_HOST:-}"
config_file="$root/.flake-host"
if [[ -z "$active_host" && -f "$config_file" ]]; then
  IFS= read -r active_host <"$config_file" || true
  active_host="${active_host//[[:space:]]/}"
fi
if [[ -z "$active_host" ]]; then
  active_host="$(detect_host_from_hostname || true)"
fi

known_hosts=()
for host_dir in "$root"/hosts/*; do
  [[ -d "$host_dir" ]] || continue
  known_hosts+=("${host_dir##*/}")
done

# Recipes whose first argument is a fixed subcommand. The picker action gets
# no extra input, so it lists one entry per subcommand; the cable action splits
# the entry into argv. Keep this in step with the usage lines in
# scripts/shell/wow-*.bash and the [doc] text in the Justfile.
declare -A subcommands=(
  [wow-addons]="check apply prune add"
  [wow-config]="push pull"
  [wow-ui]="save wipe restore"
)

# Recipes with a required positional argument cannot run from the picker
# unless they have a subcommand entry above. Ask just for the signature so new
# required-arg recipes are skipped automatically.
declare -A requires_arg=()
while IFS= read -r recipe; do
  [[ -n "$recipe" ]] && requires_arg["$recipe"]=1
done < <(
  just --justfile "$JUSTFILE" --dump --dump-format json 2>/dev/null |
    jq -r '.recipes | to_entries[] | select((.value.parameters // []) | any((.kind == "singular" or .kind == "plus") and .default == null)) | .key' 2>/dev/null
)

emit_recipe() {
  local recipe=$1 sub
  if [[ -n ${subcommands[$recipe]:-} ]]; then
    for sub in ${subcommands[$recipe]}; do
      printf '%s %s\n' "$recipe" "$sub"
    done
    return
  fi
  if [[ -n ${requires_arg[$recipe]:-} ]]; then
    return
  fi
  printf '%s\n' "$recipe"
}

for recipe in $(just --justfile "$JUSTFILE" --summary 2>/dev/null); do
  host_scoped=0
  for host in "${known_hosts[@]}"; do
    if [[ "$recipe" == "$host"-* ]]; then
      host_scoped=1
      if [[ "$host" == "$active_host" ]]; then
        emit_recipe "$recipe"
      fi
      break
    fi
  done
  if [[ "$host_scoped" == 0 ]]; then
    emit_recipe "$recipe"
  fi
done
