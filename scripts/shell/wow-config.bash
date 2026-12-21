#!/usr/bin/env bash
# Sync WoW SavedVariables between a host and Proton Drive.
#
#   flake wow-config push            # this host -> /Games/WoW/wow-config-<host>
#   flake wow-config pull [SOURCE]   # /Games/WoW/wow-config-<source> -> this host
#                                    #   (default source: desktop)
#
# Only the .lua files under WTF/ (all under SavedVariables/) are synced. .bak
# history files, Config.wtf, and layout caches stay local, so another host can
# pull the add-on and UI settings as a starting point and adjust them for its
# display.
#
# Each remote folder holds one saved-variables.tar.zst: the Proton CLI uploads
# and downloads an archive in one transfer instead of one request per add-on
# file.
#
# WOW_DIR points at the client directory (the one that holds WTF/). The default
# is the Steam Proton path of the Lightforge WoW Forever client. The Proton CLI
# must be signed in with `proton account login`.
set -euo pipefail
source "${FLAKE:?FLAKE unset — run via the 'flake' wrapper}/scripts/shell/common.sh"

wow_dir="${WOW_DIR:-$HOME/.local/share/Steam/steamapps/compatdata/3026738831/pfx/drive_c/Program Files (x86)/World of Warcraft/_forever_}"
wtf="$wow_dir/WTF"
remote_root="${WOW_CONFIG_PROTON_ROOT:-/Games/WoW}"
remote_root="${remote_root%/}"
cache_root="${XDG_DATA_HOME:-$HOME/.local/share}/wow-config"
host="$(get_host "")"
archive_name="saved-variables.tar.zst"
tmp=""

usage() {
    echo "usage: wow-config push | pull [source-host]   (default source-host: desktop)" >&2
    echo "  WOW_DIR=<client dir>  WOW_CONFIG_PROTON_ROOT=<drive path>" >&2
    exit 2
}

# Mirror only .lua files, keep the directory tree.
lua_sync() { rsync -a --include='*/' --include='*.lua' --exclude='*' --prune-empty-dirs "$1"/ "$2"/; }

require_proton() {
    local cmd
    for cmd in proton jq rsync tar zstd; do
        command_exists "$cmd" || {
            print_error "$cmd not found"
            exit 1
        }
    done
    proton --no-input account get --output json >/dev/null 2>&1 || {
        print_error "Proton CLI is not signed in — run: proton account login"
        exit 1
    }
}

# Remove anything in the managed remote folder except the archive.
clean_remote_dir() {
    local remote=$1 listing name
    local -a stale=()
    if ! listing=$(proton --no-input drive items list "$remote" --output json 2>/dev/null); then
        return 0
    fi
    while IFS= read -r name; do
        [[ -n $name && $name != "$archive_name" ]] || continue
        stale+=("$remote/$name")
    done < <(jq -r '(.items // [])[] | select(.type == "file" or .type == "folder") | .name' <<<"$listing")
    (( ${#stale[@]} )) || return 0
    print_pending "Removing ${#stale[@]} stale item(s) from $remote..."
    proton -y --no-input drive items delete "${stale[@]}" >/dev/null
}

do_push() {
    print_header "WOW-CONFIG PUSH"
    [[ -d $wtf ]] || {
        print_error "No WTF folder at: $wtf (set WOW_DIR)"
        exit 1
    }
    if command_exists pgrep && pgrep -u "$(id -u)" -x 'Wow.exe' >/dev/null 2>&1; then
        print_pending "World of Warcraft is running — SavedVariables are written on /reload or logout"
    fi

    local name="wow-config-$host"
    local stage="$cache_root/$name"
    local remote="$remote_root/$name"
    local count size work archive

    rm -rf "$stage"
    mkdir -p "$stage"
    lua_sync "$wtf" "$stage"
    count=$(find "$stage" -type f -name '*.lua' | wc -l)
    (( count > 0 )) || {
        print_error "No .lua SavedVariables files under $wtf"
        exit 1
    }

    work="$(mktemp -d)"
    tmp="$work"
    trap 'rm -rf "$tmp"' EXIT
    archive="$work/$archive_name"
    tar -C "$stage" --use-compress-program='zstd -3 -T0' -cf "$archive" .
    size=$(du -h "$archive" | cut -f1)
    print_info "$count .lua files ($size archive) -> Proton Drive $remote/$archive_name"

    if ! proton --no-input drive items list "$remote" --output json >/dev/null 2>&1; then
        print_pending "Creating Proton Drive folder $remote..."
        proton --no-input drive items create "$remote" >/dev/null
    fi
    clean_remote_dir "$remote"
    proton --no-input drive items upload --if-exists replace "$archive" "$remote"
    print_success "Pushed $count .lua files to $remote/$archive_name"
    print_info "Local snapshot: $stage"
}

do_pull() {
    local source="${1:-desktop}"
    print_header "WOW-CONFIG PULL"
    [[ -d $wow_dir ]] || {
        print_error "No WoW client at: $wow_dir (set WOW_DIR)"
        exit 1
    }

    local name="wow-config-$source"
    local remote="$remote_root/$name"
    local archive snapshot count existing

    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    print_info "Downloading $remote/$archive_name ..."
    proton --no-input drive items download "$remote/$archive_name" --dest-dir "$tmp" --force || {
        print_error "Download failed — check that $remote exists in Proton Drive"
        exit 1
    }
    archive="$tmp/$archive_name"
    snapshot="$tmp/snapshot"
    mkdir -p "$snapshot"
    tar --zstd -xf "$archive" -C "$snapshot"
    count=$(find "$snapshot" -type f -name '*.lua' | wc -l)
    (( count > 0 )) || {
        print_error "No .lua files in $remote/$archive_name"
        exit 1
    }

    mkdir -p "$wtf"
    existing=$(find "$wtf" -type f -name '*.lua' | wc -l)
    if (( existing > 0 )); then
        confirm "Overwrite $existing local .lua SavedVariables files in $wtf from $remote?" || {
            print_info "Cancelled."
            exit 0
        }
    fi
    lua_sync "$snapshot" "$wtf"
    print_success "Pulled $count .lua files from $remote/$archive_name -> $wtf"
    print_info "Adjust the interface and add-on settings for this host; nothing was pushed back."
}

case "${1:-}" in
    push)
        require_proton
        do_push
        ;;
    pull)
        require_proton
        do_pull "${2:-}"
        ;;
    *)
        usage
        ;;
esac
