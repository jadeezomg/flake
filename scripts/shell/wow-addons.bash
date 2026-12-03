#!/usr/bin/env bash
# Reconcile the instawow profile with data/wow-addons.nix.
#
#   wow-addons check   show what applying the manifest would do (read-only)
#   wow-addons apply   install missing add-ons, pin/unpin, update versions
#   wow-addons prune   remove installed add-ons not listed in the manifest
#   wow-addons add     add URLs (or paste them on stdin) to the manifest
#
# The manifest is a Nix list of instawow definition URIs. Append
# #version_eq=<version> to pin an exact release.
set -euo pipefail
source "${FLAKE:?FLAKE unset — run via the 'flake' wrapper}/scripts/shell/common.sh"
raise_fd_limit

manifest="${WOW_ADDONS_MANIFEST:-$FLAKE/data/wow-addons.nix}"
[[ -f $manifest ]] || {
    print_error "Manifest not found: $manifest"
    exit 1
}

mapfile -t defns < <(nix eval --json -f "$manifest" | jq -r '.[]')
(( ${#defns[@]} )) || {
    print_error "No add-ons in $manifest"
    exit 1
}

local_folders=()
instawow_defns=()
for item in "${defns[@]}"; do
    case $item in
        local:*) local_folders+=("${item#local:}") ;;
        *) instawow_defns+=("$item") ;;
    esac
done

base_of() { printf '%s' "${1%%#*}"; }
has_pin() { [[ $1 == *'#version_eq='* ]]; }

# Fetch once. Match by source plus the CurseForge id or the GitHub
# owner/repo slug, because GitHub definitions use the slug in their URI.
installed="$(instawow list --format json)"
installed_entry() {
    local base=$1 source key
    source=${base%%:*}
    key=${base#*:}
    jq -c --arg source "$source" --arg key "$key" \
        '.[] | select(.source == $source and (.id == $key or .slug == $key))' \
        <<<"$installed"
}

# Map a pasted add-on page URL to an instawow definition URI. File URLs lose
# their file id, so they are added unpinned; GitHub release URLs keep the tag.
defn_from_url() {
    local url=$1 rest owner repo slug tag
    case $url in
        curse:*|github:*|wago:*)
            printf '%s' "$url"
            ;;
        https://www.curseforge.com/wow/addons/*|https://curseforge.com/wow/addons/*)
            rest=${url#*curseforge.com/wow/addons/}
            slug=${rest%%[/?#]*}
            printf 'curse:%s' "$slug"
            ;;
        https://github.com/*)
            rest=${url#https://github.com/}
            owner=${rest%%/*}
            rest=${rest#*/}
            repo=${rest%%[/?#]*}
            if [[ ${url#https://github.com/} == */releases/tag/* ]]; then
                tag=${url##*/releases/tag/}
                tag=${tag%%[/?#]*}
                printf 'github:%s/%s#version_eq=%s' "$owner" "$repo" "$tag"
            else
                printf 'github:%s/%s' "$owner" "$repo"
            fi
            ;;
        https://addons.wago.io/addons/*)
            rest=${url#https://addons.wago.io/addons/}
            slug=${rest%%[/?#]*}
            printf 'wago:%s' "$slug"
            ;;
        *)
            return 1
            ;;
    esac
}

# Append one entry before the closing bracket. The manifest is a plain list;
# nixfmt (or `just fmt`) normalises it afterwards.
add_manifest() {
    local defn=$1 name=$2 escaped tmp
    escaped=${defn//\\/\\\\}
    escaped=${escaped//\"/\\\"}
    tmp=$(mktemp)
    head -n -1 "$manifest" >"$tmp"
    printf '  "%s" # %s\n' "$escaped" "$name" >>"$tmp"
    printf ']\n' >>"$tmp"
    mv "$tmp" "$manifest"
}

# CurseForge entries use the numeric id; GitHub and WAGO use the slug.
canonical_base() {
    local entry=$1 source id slug
    source=$(jq -r '.source' <<<"$entry")
    id=$(jq -r '.id' <<<"$entry")
    slug=$(jq -r '.slug' <<<"$entry")
    case $source in
        curse) printf 'curse:%s' "$id" ;;
        github) printf 'github:%s' "$slug" ;;
        wago) printf 'wago:%s' "$slug" ;;
        *) printf '%s:%s' "$source" "$id" ;;
    esac
}

manifest_has() {
    grep -Fq "\"$1\"" "$manifest" || grep -Fq "\"$1#" "$manifest"
}

case "${1:-}" in
    check)
        print_header "WOW ADDONS CHECK"
        if (( ${#local_folders[@]} )); then
            print_info "Manual add-ons (not managed by instawow): ${local_folders[*]}"
        fi
        # instawow exits non-zero when it has changes to report, so the
        # dry-run status is not a failure of the check.
        if (( ${#instawow_defns[@]} )); then
            instawow update --dry-run "${instawow_defns[@]}" || true
        fi
        ;;
    apply)
        print_header "WOW ADDONS APPLY"
        if (( ${#local_folders[@]} )); then
            print_info "Manual add-ons (not managed by instawow): ${local_folders[*]}"
        fi
        missing=()
        unpin=()
        for defn in "${instawow_defns[@]}"; do
            base=$(base_of "$defn")
            entry=$(installed_entry "$base")
            if [[ -z $entry ]]; then
                missing+=("$defn")
            elif [[ $(jq -r '.options.version_eq' <<<"$entry") == true ]] && ! has_pin "$defn"; then
                unpin+=("$base")
            fi
        done

        if (( ${#unpin[@]} )); then
            for base in "${unpin[@]}"; do
                print_info "Unpinning $base"
                instawow rollback "$base" --undo || true
            done
        fi

        if (( ${#missing[@]} )); then
            print_info "Installing ${#missing[@]} missing add-on(s)"
            instawow install --replace "${missing[@]}" || true
        fi

        print_info "Reconciling versions and pins"
        if (( ${#instawow_defns[@]} )); then
            instawow update "${instawow_defns[@]}" || true
        fi
        print_success "Manifest applied. Pinned entries stay fixed; unpinned entries follow latest."
        ;;
    prune)
        print_header "WOW ADDONS PRUNE"
        declare -A keep=()
        for defn in "${defns[@]}"; do
            keep["$(base_of "$defn")"]=1
        done

        extras=()
        names=()
        while IFS=$'\t' read -r source id slug name folders; do
            keep_local=0
            IFS=, read -ra folder_list <<<"$folders"
            for folder in "${folder_list[@]}"; do
                for local_folder in "${local_folders[@]}"; do
                    [[ $folder == "$local_folder" ]] && keep_local=1
                done
            done
            (( keep_local )) && continue
            [[ -n ${keep["$source:$id"]:-} || -n ${keep["$source:$slug"]:-} ]] && continue
            if [[ $source == github ]]; then
                extras+=("github:$slug")
            else
                extras+=("$source:$id")
            fi
            names+=("$name")
        done < <(jq -r '.[] | [.source, .id, .slug, .name, ([.folders[]?.name] | join(","))] | @tsv' <<<"$installed")

        if (( ${#extras[@]} == 0 )); then
            print_success "Nothing to prune."
            exit 0
        fi

        print_info "Add-ons not in $manifest:"
        printf '  %s\n' "${names[@]}"
        confirm "Remove these ${#extras[@]} add-on(s)?" || exit 0
        instawow remove "${extras[@]}" || true
        print_success "Pruned."
        ;;
    add)
        shift
        urls=("$@")
        if (( ${#urls[@]} == 0 )); then
            print_info "Paste add-on URLs (one per line), then Ctrl-D."
            mapfile -t urls
        fi
        (( ${#urls[@]} )) || {
            print_error "No URLs given."
            exit 1
        }

        for url in "${urls[@]}"; do
            url=${url#"${url%%[![:space:]]*}"}
            url=${url%"${url##*[![:space:]]}"}
            [[ -n $url ]] || continue
            if ! defn=$(defn_from_url "$url"); then
                print_error "Unsupported URL: $url"
                continue
            fi
            base=${defn%%#*}
            if [[ $url == *'/files/'* ]]; then
                print_info "File URL: adding the add-on unpinned; pin with #version_eq=<version> if needed."
            fi

            entry=$(installed_entry "$base")
            if [[ -z $entry ]]; then
                print_info "Installing $defn"
                instawow install --replace "$defn" || true
                installed=$(instawow list --format json)
                entry=$(installed_entry "$base")
            fi
            if [[ -z $entry ]]; then
                print_error "Instawow could not install $defn; not adding it."
                continue
            fi

            canonical=$(canonical_base "$entry")
            if manifest_has "$base" || manifest_has "$canonical"; then
                print_info "Already in manifest: $canonical"
                continue
            fi

            pin=''
            if [[ $defn == *'#version_eq='* ]]; then
                pin="#${defn#*#}"
            elif [[ $(jq -r '.options.version_eq' <<<"$entry") == true ]]; then
                pin="#version_eq=$(jq -r '.version' <<<"$entry")"
            fi

            if [[ -n $pin ]]; then
                print_info "Updating ${canonical}${pin}"
                instawow update "${canonical}${pin}" || true
            else
                print_info "Updating ${canonical}"
                instawow update "${canonical}" || true
            fi

            entry=$(installed_entry "$canonical")
            if [[ -z $entry ]]; then
                print_error "Instawow could not reconcile $canonical; not adding it."
                continue
            fi
            name=$(jq -r '.name' <<<"$entry" | tr '\n\r' '  ')
            add_manifest "${canonical}${pin}" "$name"
            print_success "Added $name: ${canonical}${pin}"
        done
        if command -v nixfmt >/dev/null 2>&1; then
            nixfmt "$manifest"
        else
            print_info "Run 'just fmt' to format $manifest."
        fi
        ;;
    *)
        echo "usage: wow-addons check|apply|prune|add" >&2
        exit 2
        ;;
esac
