#!/bin/bash
set -e

# 供维护者打包 Neovim 插件为浅克隆压缩包（nvim.tar.gz），缩小体积方便中国大陆加速下载

plug_dir="$HOME/.local/share/nvim/lazy"
tar_path="${PWD}/nvim.tar.gz"
stage_dir="$(mktemp -d)"
trap 'rm -rf "$stage_dir"' EXIT

for dir in "$plug_dir"/*; do
	[ -d "$dir" ] || continue
	name="$(basename "$dir")"
	[ "$name" = "coc.nvim" ] && continue

	if [ -d "$dir/.git" ]; then
		orig_url="$(git -C "$dir" remote get-url origin 2>/dev/null || true)"
		branch="$(git -C "$dir" symbolic-ref --short -q HEAD 2>/dev/null || true)"
		if [ -n "$branch" ]; then
			git clone --quiet --depth=1 --no-local --branch "$branch" "file://$dir" "$stage_dir/$name"
		else
			git clone --quiet --depth=1 --no-local "file://$dir" "$stage_dir/$name"
		fi
		if [ -n "$orig_url" ]; then
			git -C "$stage_dir/$name" remote set-url origin "$orig_url"
		fi
		git -C "$stage_dir/$name" gc --quiet --prune=now
	else
		cp -a "$dir" "$stage_dir/$name"
	fi
done

# 排除与当前架构强绑定的编译产物，保证跨平台可用且压缩包精简
rm -f "$stage_dir"/nvim-treesitter/parser/*.so 2>/dev/null || true
find "$stage_dir" -name '.DS_Store' -delete

rm -f "$tar_path"
COPYFILE_DISABLE=1 tar -czf "$tar_path" -C "$stage_dir" .
ls -lh "$tar_path"
