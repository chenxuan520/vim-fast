local opt = vim.opt
local g = vim.g

-- Leader 键必须在 lazy.nvim 加载插件前设置
g.mapleader = ","

-- Base config
vim.cmd("filetype plugin indent on")
vim.cmd("syntax enable")

opt.errorbells = false
opt.visualbell = true
opt.cmdheight = 1
opt.showcmd = true
opt.textwidth = 0
opt.ruler = true
opt.laststatus = 3
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.whichwrap:append("<,>,h,l")
opt.ttimeoutlen = 0
opt.virtualedit = { "block", "onemore" }
opt.showmode = false
opt.hidden = true
opt.matchpairs:append("<:>")
opt.background = "dark"
-- opt.maxmempattern = 10240
opt.jumpoptions = "stack"

-- Code indent and typesetting
opt.autoindent = true
opt.cindent = true
opt.cinoptions = "g0,:0,N-s,(0"
opt.smartindent = true
opt.expandtab = false
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.smarttab = true
opt.wrap = false
opt.backspace = { "indent", "eol", "start" }
opt.foldenable = false
opt.list = true
opt.listchars = { tab = "¦ " }
opt.sidescroll = 0
opt.sidescrolloff = 4

-- Completion
opt.wildmenu = true
opt.completeopt:remove("preview")

-- Search
opt.hlsearch = true
opt.incsearch = true
opt.ignorecase = true
opt.smartcase = true

-- Cache & files
opt.backup = false
opt.swapfile = false
opt.autoread = true
opt.autowrite = true
opt.confirm = true

-- Encoding & language
opt.langmenu = "zh_CN.UTF-8"
opt.helplang = "cn"
opt.encoding = "utf-8"
opt.fileencodings = { "utf-8", "ucs-bom", "gbk", "cp936", "gb2312", "gb18030" }

-- GUI config
if vim.fn.has("gui_running") == 1 then
    opt.guifont = "DroidSansMono Nerd Font Regular 14"
    opt.guioptions:remove({ "m", "T", "L", "r", "b" })
    opt.showtabline = 0
    opt.guicursor = "n-v-c:ver5"
end

-- Builtin matchit plugin
vim.cmd("runtime macros/matchit.vim")

-- Builtin autoload/ftplugin globals
g.termdebug_wide = 1
g.markdown_fold_enable = 1
g.findkey_mode = 0
g.gitgutter_sign_able = 1
g.gitgutter_highlight_able = 0
g.cursorline_delay = 0
g.term_cmd = "~/.local/bin/ici"

-- 主题：使用仓库内置 colors/tokyonight.vim
opt.termguicolors = true
g.tokyonight_style = "night" -- 可选：night, storm
g.tokyonight_enable_italic = 1
pcall(vim.cmd.colorscheme, "tokyonight")
