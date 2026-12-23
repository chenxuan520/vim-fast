#!/bin/bash
set -e

read -r -p "please input your name:" name
read -r -p "please input your email:" email

python3 - "$name" "$email" <<'PY'
import glob
import json
import os
import re
import sys

name, email = sys.argv[1], sys.argv[2]
home = os.path.expanduser("~")

def update_file(path, transform):
    real = os.path.realpath(path)
    if not os.path.isfile(real):
        return
    with open(real, "r", encoding="utf-8") as f:
        content = f.read()
    new_content = transform(content)
    if new_content != content:
        with open(real, "w", encoding="utf-8") as f:
            f.write(new_content)

# Vimrc
update_file(
    os.path.join(home, ".vimrc"),
    lambda s: re.sub(
        r"chenxuan[^5]",
        lambda _: name + "'",
        s.replace(" chenxuan", " " + name).replace("1607772321@qq.com", email),
    ),
)

# Neovim Lua files
lua_name = json.dumps(name, ensure_ascii=False)
lua_email = json.dumps(email, ensure_ascii=False)
update_file(
    os.path.join(home, ".config/nvim/lua/plugins/edit.lua"),
    lambda s: re.sub(
        r"snips_email = .*",
        lambda _: f"snips_email = {lua_email}",
        re.sub(r"snips_author = .*", lambda _: f"snips_author = {lua_name}", s),
    ),
)
update_file(
    os.path.join(home, ".config/nvim/lua/core/commands.lua"),
    lambda s: re.sub(
        r"iab ;e .*",
        lambda _: f"iab ;e {email}",
        re.sub(r"iab ;n .*", lambda _: f"iab ;n {name}", s),
    ),
)

# Shared ftplugin comments
seen_real = set()
for pattern in (
    os.path.join(home, ".vim/ftplugin/*/comment.vim"),
    os.path.join(home, ".config/nvim/ftplugin/*/comment.vim"),
):
    for path in glob.glob(pattern):
        real = os.path.realpath(path)
        if real not in seen_real:
            seen_real.add(real)
            update_file(
                real,
                lambda s: s.replace("chenxuan", name).replace("1607772321@qq.com", email),
            )
PY

echo "change ok"
