#!/usr/bin/env bash
set -euo pipefail
. "$(CDPATH= cd -- "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)/.setup-lib.sh"

setup vim \
    --pacman "vim" \
    --apt "vim" \
    --pkgin "vim" \
    --ips "editor/vim"
setup git \
    --pacman "git" \
    --apt "git" \
    --pkgin "git" \
    --ips "developer/versioning/git"
link vimrc .vimrc
link colors .vim/colors

if [ ! -d "$HOME/.vim/bundle/Vundle.vim" ]; then
    git clone https://github.com/VundleVim/Vundle.vim.git "$HOME/.vim/bundle/Vundle.vim"
    vim +PluginInstall +qall
fi
