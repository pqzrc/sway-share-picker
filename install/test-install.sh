#!/usr/bin/env bash
# Keep the real session and all its config files out of this test.
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox/test home"
export XDG_CONFIG_HOME="$sandbox/custom config"
picker="$HOME/Scripts/share-picker"
portal="$XDG_CONFIG_HOME/xdg-desktop-portal-wlr"

./install.sh --check
[[ ! -e $picker && ! -e $portal ]]
./install.sh
./install.sh
[[ -x $picker && $picker -ef Scripts/share-picker ]]
[[ $portal/sway -ef .config/xdg-desktop-portal-wlr/sway ]]
./install.sh --uninstall
[[ ! -L $picker && ! -L $portal/sway ]]

printf 'keep this config\n' > "$portal/config"
if ./install.sh; then exit 1; fi
[[ ! -e $picker && ! -e $portal/sway ]]
mv "$portal/config" "$portal/sway"
if ./install.sh; then exit 1; fi
[[ ! -e $picker ]]
./install.sh --script-only
[[ -x $picker ]]
./install.sh --uninstall
[[ ! -L $picker && $(<"$portal/sway") == 'keep this config' ]]

cp Scripts/share-picker "$picker"
./install.sh --script-only
./install.sh --uninstall
[[ -f $picker && ! -L $picker ]]
echo 'PASS: dry run, install, reinstall, conflict handling and uninstall'
