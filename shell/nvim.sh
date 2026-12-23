#!/bin/bash
function main(){
	echo 'it will change init.lua please make sure existing nvim config has been backed up'
	read -p "continue?[y/n]" ch
	if [[ $ch == "n" ]] || [[ $ch == "N" ]]; then
		return
	fi
	type nvim
	if [ $? == 1 ];then
		# not mac system
		if [ "$(uname)" != "Darwin" ]; then
			sudo apt update
			sudo apt install -y neovim
		else
			brew install neovim
		fi
	fi

	pip3 install neovim
	pip3 install pynvim

	mkdir -p ~/.config/nvim
	rm -f ~/.config/nvim/init.vim ~/.config/nvim/init.lua
	ln -sfn "$PWD/init.lua" ~/.config/nvim/init.lua
	ln -sfn "$PWD/coc/coc-settings.json" ~/.config/nvim/coc-settings.json
	ln -sfn "$PWD/autoload" ~/.config/nvim/autoload
	ln -sfn "$PWD/ftplugin" ~/.config/nvim/ftplugin
	ln -sfn "$PWD/lua" ~/.config/nvim/lua
	cp "$PWD/shell/nvr.py" ~/.config/nvim/nvr.py
	if [ -d ~/.config/nvim/colors ] && [ ! -L ~/.config/nvim/colors ]; then
		rm -rf ~/.config/nvim/colors
	fi
	ln -sfn "$PWD/colors" ~/.config/nvim/colors

	# plug install（全程优先走 Gitee 国内镜像，避免直接访问 GitHub 卡顿）
	mkdir -p ~/.local/share/nvim/lazy/
	local_pack_ok=0
	if wget -O "$PWD/nvim.tar.gz" https://gitee.com/mirrorvim/vim-fast/releases/download/latest/nvim.tar.gz; then
		tar -zxvf "$PWD/nvim.tar.gz" -C ~/.local/share/nvim/lazy/
		rm -f "$PWD/nvim.tar.gz"
		local_pack_ok=1
	fi

	if [ ! -d ~/.local/share/nvim/lazy/coc.nvim ]; then
		if [ -d ~/.vim/plugged/coc.nvim ]; then
			cp -r ~/.vim/plugged/coc.nvim ~/.local/share/nvim/lazy/
		else
			git clone --depth=1 -b release https://gitee.com/zgpio/coc.nvim.git ~/.local/share/nvim/lazy/coc.nvim
		fi
	fi

	if [ "$local_pack_ok" != "1" ]; then
		nvim --headless "+Lazy! install" +qa
	fi

	color="$(tput setaf 6)"
	normal="$(tput sgr0)"
	printf "${color}"
	echo '       _            __          _   '
	echo '      (_)          / _|        | |  '
	echo '__   ___ _ __ ___ | |_ __ _ ___| |_ '
	echo '\ \ / / | "_ " _ \|  _/ _" / __| __|'
	echo ' \ V /| | | | | | | || (_| \__ \ |_ '
	echo '  \_/ |_|_| |_| |_|_| \__,_|___/\__|'
	echo ''
	echo "nvim install ok"
	echo 'Just enjoy it!'
	echo 'p.s. Follow me at https://github.com/chenxuan520.'
	echo ''
	printf "${normal}"
}
main
