#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

setup fc-cache \
    --pacman "fontconfig" \
    --apt "fontconfig" \
    --pkgin "fontconfig" \
    --ips "system/library/fontconfig"

font_dir="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/NerdFontsSymbolsOnly"
fontconfig_dir="${XDG_CONFIG_HOME:-$HOME/.config}/fontconfig/conf.d"
link SymbolsNerdFont-Regular.ttf "$font_dir/SymbolsNerdFont-Regular.ttf"
link SymbolsNerdFontMono-Regular.ttf "$font_dir/SymbolsNerdFontMono-Regular.ttf"
link 10-nerd-font-symbols.conf "$fontconfig_dir/10-nerd-font-symbols.conf"
fc-cache -f
