#!/usr/bin/env bash
# Link only the two runtime files. Do not edit the user's existing rice.
set -euo pipefail

root=$(cd -- "$(dirname -- "$0")" && pwd -P)
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}/xdg-desktop-portal-wlr
sources=("$root/Scripts/share-picker" "$root/.config/xdg-desktop-portal-wlr/sway")
targets=("$HOME/Scripts/share-picker" "$config_dir/sway")

usage() {
    echo 'Usage: ./install.sh [--check | --script-only | --uninstall]'
}

mode=${1:-install}
if (( $# > 1 )); then usage >&2; exit 2; fi
case "$mode" in
    install|--check) ;;
    --script-only) targets=("${targets[0]}") ;;
    --uninstall)
        for i in 1 0; do
            path=${targets[i]}
            if [[ -L $path && $(readlink -- "$path") == "${sources[i]}" ]]; then
                unlink -- "$path"
                echo "Removed $path"
            fi
        done
        exit 0 ;;
    --help|-h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac

# A new desktop-specific config would hide an existing generic config.
if [[ $mode != --script-only && ! -e $config_dir/sway && -e $config_dir/config ]]; then
    echo "Existing $config_dir/config: use --script-only and merge the chooser settings (see README)." >&2
    exit 1
fi

# Check both destinations before making either link, including broken symlinks.
pending=()
for i in "${!targets[@]}"; do
    path=${targets[i]}
    source_file=${sources[i]}
    if [[ $path -ef $source_file ]]; then
        echo "Already linked: $path"
    elif [[ -f $path ]] && cmp -s -- "$source_file" "$path" && [[ $i != 0 || -x $path ]]; then
        echo "Keeping identical copy: $path"
    elif [[ -e $path || -L $path ]]; then
        echo "Refusing to overwrite $path. See README for manual setup." >&2
        exit 1
    else
        echo "Link: $path -> $source_file"
        pending+=("$i")
    fi
done

if [[ $mode == --check ]]; then exit 0; fi
for i in "${pending[@]}"; do
    mkdir -p -- "$(dirname -- "${targets[i]}")"
    ln -sT -- "${sources[i]}" "${targets[i]}"
done
echo 'Try ~/Scripts/share-picker --preview in Sway.'
