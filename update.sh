#!/bin/bash
git pull
if [ -f ~/.vimrc ] && command -v vim >/dev/null 2>&1; then
	vim -c "PlugInstall" -c "qa"
fi
if [ -f ~/.config/nvim/init.lua ] && command -v nvim >/dev/null 2>&1; then
	nvim --headless "+Lazy! sync" +qa
fi

echo '       _            __          _   '
echo '      (_)          / _|        | |  '
echo '__   ___ _ __ ___ | |_ __ _ ___| |_ '
echo '\ \ / / | "_ " _ \|  _/ _" / __| __|'
echo ' \ V /| | | | | | | || (_| \__ \ |_ '
echo '  \_/ |_|_| |_| |_|_| \__,_|___/\__|'
echo ''
echo 'update ok'
echo 'Just enjoy it!'
echo 'p.s. Follow me at https://github.com/chenxuan520.'
echo ''
