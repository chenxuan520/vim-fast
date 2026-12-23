# AGENTS.md

本文件面向在本仓库协作的 AI Agent，说明仓库架构、Vim / Neovim 双轨边界、模块职责、隐式契约及验证方式。

## 1. 仓库定位与双轨维护边界

`vim-fast` 同时维护 **Neovim（主力，纯 Lua 配置）** 与 **Vim（`.vimrc`，继续兼容维护）**，两者共享底层的 Vimscript 工具库与文件类型扩展：

```text
vim-fast/
├── init.lua                # Neovim 唯一入口（纯 Lua）
├── lua/
│   ├── core/               # Neovim 核心配置（无第三方插件依赖）
│   │   ├── options.lua     # 基础选项、缩进、搜索、编码、GUI、主题与内置脚本变量
│   │   ├── compat.lua      # 暴露给共享 ftplugin/*.vim 的极薄 Vimscript 全局兼容桥接
│   │   ├── utils.lua       # 通用 Lua 工具函数（buffer 切换/关闭、最近关闭、终端打开文件等）
│   │   ├── menu.lua        # 右键 PopUp 菜单系统（同时兼容 Vimscript ftplugin 与 Lua 注册）
│   │   ├── autocmds.lua    # 通用 autocmd（终端、光标恢复、最近关闭、PreCode、右键菜单）
│   │   ├── commands.lua    # 自定义用户命令与命令行缩写
│   │   └── keymaps.lua     # 通用快捷键（非第三方插件）
│   ├── builtin/            # 自研内置插件的纯 Lua 实现（Neovim 专用，按需懒加载，对应 autoload/）
│   │   ├── cursorline.lua      # 光标下单词/搜索高亮
│   │   ├── editorconfig.lua    # .editorconfig 解析与应用
│   │   ├── findkey.lua         # 快捷键反查与定位
│   │   ├── gutter.lua          # 轻量 Git diff 标记、跳转、恢复、折叠与预览
│   │   ├── highlightcolor.lua  # #RGB/#RRGGBB/rgb()/rgba() 颜色高亮
│   │   ├── mdbook.lua          # mdbook SUMMARY.md 自动生成
│   │   ├── multcursor.lua      # 多光标选择与批量应用
│   │   ├── obj.lua             # 自定义文本对象（参数/缩进/高亮/大词/分隔符）
│   │   ├── precode.lua         # 代码模板读取插入
│   │   ├── smooth_scroll.lua   # 平滑滚屏
│   │   └── termtask.lua        # 项目任务管理、根目录探测与命令执行
│   ├── config/
│   │   └── lazy.lua        # lazy.nvim bootstrap 与 setup 入口（仅负责 import "plugins"）
│   └── plugins/            # lazy.nvim 插件 spec（每个插件的声明、keys、opts、config 收拢在一处）
│       ├── ui.lua          # lualine, bufferline, my-vim-dashboard, nvim-scrollbar
│       ├── explorer.lua    # nvim-tree, oil
│       ├── lsp.lua         # coc.nvim, tagbar, vista
│       ├── search.lua      # LeaderF
│       ├── git.lua         # gitsigns, diffview, vim-fugitive
│       ├── edit.lua        # nvim-surround, nvim-autopairs, flash, tabular, vim-snippets, asyncrun（注释用 Nvim 0.11 原生 gc）
│       ├── lang.lua        # nvim-treesitter, thrift
│       └── ai.lua          # codeium, vim-ai-doubao
├── .vimrc                  # Vim 主配置（vim-plug 管理，不要把纯 Neovim/Lua 逻辑写入此处）
├── vimrc-no-plug           # 无插件单文件版 Vim 配置
├── coc/coc-settings.json   # Vim 与 Neovim 共享的 coc.nvim 配置
├── autoload/               # Vim/Neovim 共享的 Vimscript 内置能力（termtask/gutter/obj/findkey 等）
├── ftplugin/               # Vim/Neovim 共享的文件类型扩展（模板、注释、测试、右键菜单等）
├── colors/                 # 共享配色方案（默认 tokyonight）
└── shell/                  # 安装与环境迁移脚本（install.sh / shell/nvim.sh 等）
```

## 2. 开发与修改规范

1. **Neovim 配置一律写 Lua，禁止回退混杂**
   - 新增或修改 Neovim 选项、按键、命令、autocmd，放到 `lua/core/` 对应模块。
   - 新增或修改自研内置插件的 Neovim 实现，放到 `lua/builtin/`（按需懒加载，不阻塞启动）；对应 Vim 侧脚本保留在 `autoload/`。
   - 新增或修改 Neovim 插件配置，**将插件声明、全局变量（`init`）、快捷键（`keys`）、`opts`/`config` 全部收拢到 `lua/plugins/` 对应的单个 spec 中**，不要把插件按键散落到 `core/keymaps.lua` 或用 `vim.cmd` 写大段 Vimscript 胶水。
   - 不要重新创建根目录 `init.vim`（`~/.config/nvim/` 同时存在 `init.vim` 和 `init.lua` 会触发 Neovim 冲突错误）。

2. **维护共享层（`autoload/`、`ftplugin/`、`coc/`）时必须兼顾 Vim 与 Neovim**
   - `autoload/*.vim` 和 `ftplugin/*/*.vim` 会同时被 Vim（`.vimrc`）和 Neovim（`init.lua`）加载，修改时避免在通用文件里无条件依赖仅 Neovim 存在的 API（如必须使用，用 `has('nvim')` 隔离；纯 Neovim 插件专用目录如 `ftplugin/NvimTree/` 除外）。
   - 如果改动的是通用行为且用户要求双端同步，才同步修改 `.vimrc`；否则不要顺手改动 `.vimrc`。

3. **必须遵守的 `ftplugin/` 隐式全局契约**
   以下 Vimscript 全局符号被 `ftplugin/` 中多个文件直接调用，**不得随意删除或改名**（Neovim 侧由 `lua/core/menu.lua` 与 `lua/core/compat.lua` 提供桥接）：
   - `g:rightmouse_popupmenu`（dict，key 为 filetype，value 为菜单构造函数）
   - `g:rightmouse_extramenu`（list，附加菜单钩子）
   - `MouseConfig()`、`AddMouseMenu(fn)`、`RightMouseMenu()`
   - `g:SetTypeIndex(index_type, index_num)`（`cpp`/`lua`/`sh`/`html`/`javascript` 等 ftplugin 调用）
   - `VimFastSetPreCode()`（各 ftplugin 定义，`BufNewFile` 自动调用）
   - Neovim 0.11+ 内置 `nvim.popupmenu` augroup 会在 `MenuPopup` 时与自定义 `unmenu PopUp` 冲突报 `E329`，`lua/core/menu.lua` 负责清理该内置组，不可移除。

4. **敏感信息与个人配置注意**
   - 仓库内已有的个人配置（如 `coc/coc-settings.json`、作者名/邮箱）不要擅自覆盖或外泄。
   - 修改 `init.lua` 或 `lua/` 后，不要擅自修改用户本机 `~/.config/nvim` 软链，除非用户明确要求。

## 3. 隔离验证方法（推荐）

修改 Neovim Lua 配置后，**在不触碰 `~/.config/nvim` 的前提下**，使用临时配置目录 + 复用本机已装插件做真实 `nvim --headless` 回归验证：

```bash
TEST_CFG="$(mktemp -d)"
mkdir -p "$TEST_CFG/nvim"
ln -s "$PWD/init.lua" "$TEST_CFG/nvim/init.lua"
ln -s "$PWD/lua" "$TEST_CFG/nvim/lua"
ln -s "$PWD/autoload" "$TEST_CFG/nvim/autoload"
ln -s "$PWD/ftplugin" "$TEST_CFG/nvim/ftplugin"
ln -s "$PWD/colors" "$TEST_CFG/nvim/colors"
ln -s "$PWD/coc/coc-settings.json" "$TEST_CFG/nvim/coc-settings.json"

# 1. 基础启动零报错检查
XDG_CONFIG_HOME="$TEST_CFG" nvim --headless -c 'lua assert(vim.v.errmsg == "", vim.v.errmsg)' +qa

# 2. 常见 filetype 加载与 MenuPopup 回归检查
XDG_CONFIG_HOME="$TEST_CFG" nvim --headless \
  -c 'enew | setfiletype cpp' \
  -c 'enew | setfiletype go' \
  -c 'enew | setfiletype python' \
  -c 'enew | setfiletype lua' \
  -c 'enew | setfiletype markdown' \
  -c 'doautocmd MenuPopup' \
  -c 'lua assert(vim.v.errmsg == "", vim.v.errmsg)' \
  +qa

rm -rf "$TEST_CFG"
```

如需在本机切换生效（由用户确认后执行）：

```bash
rm -f ~/.config/nvim/init.vim
ln -s "$PWD/init.lua" ~/.config/nvim/init.lua
```
