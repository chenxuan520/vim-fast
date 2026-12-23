local utils = require("core.utils")
local menu = require("core.menu")
local map = vim.keymap.set

-- Reload config & Lazy UI
map("n", "<leader><leader>s", ":source $MYVIMRC<CR>", { desc = "Reload init.lua" })
map("n", "<leader><leader>S", ":source <C-r>=expand('%:p')<CR><CR>", { desc = "Source current file" })
map("n", "<leader><leader>i", ":Lazy<CR>", { desc = "Open Lazy" })

-- Buffers
map("n", "<C-p>", function()
    utils.change_buffer("p")
end, { silent = true, desc = "Previous normal buffer" })
map("n", "<C-n>", function()
    utils.change_buffer("n")
end, { silent = true, desc = "Next normal buffer" })
map("n", "H", function()
    utils.change_buffer("p")
end, { silent = true, desc = "Previous normal buffer" })
map("n", "L", function()
    utils.change_buffer("n")
end, { silent = true, desc = "Next normal buffer" })
map("n", "<C-m>", function()
    if vim.bo.buftype == "" then
        return ":w<CR>"
    elseif vim.bo.buftype == "terminal" then
        return "i<CR>"
    end
    local info = vim.fn.getwininfo(vim.fn.win_getid())[1]
    if info and info.quickfix ~= 0 then
        return "<CR>:cclose<CR>"
    elseif info and info.loclist ~= 0 then
        return "<CR>:lclose<CR>"
    end
    return "<CR>"
end, { silent = true, expr = true, desc = "Context-aware Enter" })
map("n", "<leader>d", utils.close_buf, { silent = true, desc = "Close buffer smartly" })
map("n", "<space>q", utils.open_recent_close, { silent = true, nowait = true, desc = "Recent closed buffers" })

-- Insert mode cursor & editing movement
map("i", "<C-j>", "<Down>", { remap = true })
map("i", "<C-k>", "<Up>", { remap = true })
map("i", "<C-l>", "<Right>", { remap = true })
map("i", "<C-h>", "<Left>", { remap = true })
map("i", "<C-e>", "<End>")
map("i", "<C-a>", "<C-o>^")
map("i", "<C-d>", "<Del>")
map("v", "<C-d>", "<Del>")
map("i", "<C-f>", "<C-o>w")
map("i", "<C-v>", "<C-o>D")
map("i", "<C-b>", utils.ctrl_b, { expr = true })
map("i", "jk", "<Esc>")

-- Select paste & line delete
map("s", "<C-v>", '<Space><BS><C-o>"0P')
map("i", "<C-q>", "<C-o>dd")
map("s", "<C-q>", "<C-o>dd")

-- Jump to next/previous {}
map("n", "<C-y>", "/{<CR>:noh<CR>va}<C-g>")
map("n", "<C-t>", "?}<CR>:noh<CR>va{<C-g>")
map({ "i", "v" }, "<C-y>", "<C-[>/{<CR>:noh<CR>va}<C-g>")
map({ "i", "v" }, "<C-t>", "<C-[>?}<CR>:noh<CR>va{<C-g>")

-- System clipboard & register 0 yank/paste
map("v", "<leader><leader>y", '"+y')
map("v", "Y", '"+y')
map({ "n", "v" }, "<leader><leader>p", '"+p')
map({ "n", "v" }, "<leader><leader>P", '"+P')
map({ "n", "v" }, "<leader>p", '"0p')
map({ "n", "v" }, "<leader>P", '"0P')

-- Ctags jump
map("n", "<C-]>", function()
    return utils.find_tags(vim.fn.expand("<cword>"))
end, { expr = true })
map("v", "<C-]>", '"sy:TagFind <C-r>=@s<CR><CR>', { nowait = true })

-- Termdebug
map("n", "<leader><leader>d", ":packadd termdebug<CR>:Termdebug ")
map("n", "<F5>", ":packadd termdebug<CR>:Termdebug ")
map("n", "<F6>", ":Break<CR>")
map("n", "<F7>", ":Over<CR>")
map("n", "<F8>", ":Step<CR>")

-- Terminal console
map("t", "<C-\\>", "<C-\\><C-n>")
map("t", "<C-o>", "~/.config/nvim/nvr.py -l ")
map("t", "<C-]>", "~/.config/nvim/nvr.py -l ;exit<Left><Left><Left><Left><Left>")
map("t", "<C-z>", "exit<CR>")
map("n", "<leader><leader>T", ":belowright split +resize\\ <C-r>=winheight(0)/3<CR><CR>:term<CR>")
map("n", "<leader><leader>t", ":vsplit<CR>:term<CR>")
map("n", "<space><space>t", ":tabe<CR>:term<CR>", { silent = true })
map("n", "<space><space>T", ':let @s=expand("%:p:h")<CR>:tabe<CR>:term $SHELL -c "cd <C-r>=@s<CR>;$SHELL"<CR>', { silent = true })
map("t", "<C-w>l", "<C-\\><C-n><C-w>l")
map("t", "<C-w>h", "<C-\\><C-n><C-w>h")
map("t", "<C-w>j", "<C-\\><C-n><C-w>j")
map("t", "<C-w>k", "<C-\\><C-n><C-w>k")

-- Lazygit & lf
map("n", "<space>g", function()
    utils.open_terminal_tool("lazygit", "LAZYGIT_FILE")
end, { silent = true, desc = "Open lazygit" })
map("n", "<space>G", ':let @s=expand("%")<CR>:tabe<CR>:term lazygit -f <C-r>s<CR>', { silent = true, desc = "Lazygit current file" })
map("n", "<space>E", function()
    utils.open_terminal_tool("lf " .. (vim.env.HOME or ""), "OPEN_FILE")
end, { silent = true, desc = "Open lf at HOME" })
map("n", "<space>e", function()
    utils.open_terminal_tool("lf", "OPEN_FILE")
end, { silent = true, desc = "Open lf" })

-- Window resize, navigation & movement
map("n", "<C-Up>", "<C-w>+")
map("n", "<C-Down>", "<C-w>-")
map("n", "<C-Left>", "<C-w><")
map("n", "<C-Right>", "<C-w>>")

map("n", "<C-k>", "<C-w>k")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-h>", "<C-w>h")
map("n", "<C-l>", "<C-w>l")
map("n", "<S-Up>", "<C-w>k")
map("n", "<S-Down>", "<C-w>j")
map("n", "<S-Left>", "<C-w>h")
map("n", "<S-Right>", "<C-w>l")

map("n", "<C-S-Up>", "<C-w>K")
map("n", "<C-S-Down>", "<C-w>J")
map("n", "<C-S-Left>", "<C-w>H")
map("n", "<C-S-Right>", "<C-w>L")

-- Quickfix
map("n", "]q", ":cnext<CR>")
map("n", "[q", ":cprevious<CR>")
map("n", "\\q", ":cclose<CR>")
map("n", "=q", ":copen<CR>")
map("n", "]Q", function()
    local ok, err = pcall(vim.cmd, "cnext")
    if not ok then
        vim.notify(tostring(err), vim.log.levels.WARN)
        return
    end
    utils.qf_popup()
end)
map("n", "[Q", function()
    local ok, err = pcall(vim.cmd, "cprevious")
    if not ok then
        vim.notify(tostring(err), vim.log.levels.WARN)
        return
    end
    utils.qf_popup()
end)

-- Mouse toggle
map("n", "=m", menu.reset, { silent = true, nowait = true })
map("n", "\\m", ":set mouse=<CR>", { silent = true, nowait = true })

-- Indent line / spell / wrap / line numbers / fold / tabs / hlsearch toggles
map("n", "=i", ":set list lcs=tab:¦\\ <CR>", { silent = true, nowait = true })
map("n", "\\i", ":set nolist<CR>", { silent = true, nowait = true })

map("n", "=s", ":setlocal spell<CR>", { silent = true, nowait = true })
map("n", "\\s", ":setlocal nospell<CR>", { silent = true, nowait = true })

map("n", "=r", function()
    vim.wo.wrap = true
    map({ "n", "v", "o" }, "j", "gj", { buffer = true })
    map({ "n", "v", "o" }, "k", "gk", { buffer = true })
end, { silent = true, nowait = true })
map("n", "\\r", function()
    vim.wo.wrap = false
    pcall(vim.keymap.del, { "n", "v", "o" }, "j", { buffer = true })
    pcall(vim.keymap.del, { "n", "v", "o" }, "k", { buffer = true })
end, { silent = true, nowait = true })

map("n", "=n", ":setlocal norelativenumber<CR>", { silent = true, nowait = true })
map("n", "\\n", ":setlocal relativenumber<Bar>setlocal number<CR>", { silent = true, nowait = true })

map("n", "=N", ":setlocal norelativenumber<CR>:setlocal nonumber<CR>:set nolist<CR>", { silent = true, nowait = true })
map("n", "\\N", ":setlocal relativenumber<CR>:setlocal number<CR>:set list lcs=tab:¦\\ <CR>", { silent = true, nowait = true })

map("n", "=z", ":setlocal fdm=indent<CR>:setlocal fen<CR>", { silent = true, nowait = true })
map("n", "\\z", ":setlocal fdm=manual<CR>:setlocal nofen<CR>", { silent = true, nowait = true })
map("n", "=o", "zO", { silent = true, nowait = true })
map("n", "\\o", "zC", { silent = true, nowait = true })
map("n", "<BS>", function()
    return vim.fn.foldlevel(".") > 0 and "zc" or "<BS>"
end, { silent = true, nowait = true, expr = true })

map("n", "=t", ":tabnew<CR>", { silent = true, nowait = true })
map("n", "\\t", ":tabc<CR>", { silent = true, nowait = true })
map("n", "[t", ":tabp<CR>", { silent = true, nowait = true })
map("n", "]t", ":tabn<CR>", { silent = true, nowait = true })

map("n", "\\h", ":noh<CR>", { silent = true, nowait = true })
map("n", "=h", ":set hlsearch<CR>", { silent = true, nowait = true })

-- Auto indent detect & whitespace cleanup
map("n", "=<Tab>", utils.indent_set, { silent = true })
map("n", "d<Space>", ":%s/ *$//g<CR>:noh<CR><C-o>", { silent = true, nowait = true })
map("n", "g<Space>", ':syntax match DiffDelete " *$"<CR>', { nowait = true })
map("n", "dl", ":g/^\\s*$/d<CR>", { silent = true, nowait = true })

-- Visual search & macros
map("x", "g/", '"sy/\\V<C-r>=@s<CR>', { remap = true })
map("x", "@", ":normal @")
map("n", "<C-q>", "@@", { silent = true })

-- Builtin Lua plugins (lua/builtin/*.lua, lazy-required on keypress)
map("n", "<space>c", ":TaskRun ")
map("n", "<space>C", function()
    require("builtin.termtask").config_edit()
end, { silent = true })

map("n", "<leader>h", function()
    require("builtin.findkey").get_key_msg(0)
end)
map("n", "-h", function()
    require("builtin.findkey").get_key_msg(1)
end, { silent = true })
map("n", "]h", function()
    require("builtin.findkey").open_file(1)
end, { silent = true })
map("n", "[h", function()
    require("builtin.findkey").open_file(0)
end, { silent = true })

map("n", "=c", function()
    require("builtin.highlightcolor").enable()
end, { silent = true, nowait = true })
map("n", "\\c", function()
    require("builtin.highlightcolor").disable()
end, { silent = true, nowait = true })

map("n", "<C-s>", function()
    require("builtin.multcursor").choose()
end, { silent = true })
map("n", "-s", function()
    require("builtin.multcursor").toggle()
end, { silent = true })

map("n", "=E", function()
    require("builtin.editorconfig").enable()
end, { silent = true })
map("n", "\\E", function()
    require("builtin.editorconfig").disable()
end, { silent = true })
map("n", "-E", function()
    require("builtin.editorconfig").edit_config_file()
end, { silent = true })

map("n", "=f", function()
    require("builtin.cursorline").enable()
end, { silent = true, nowait = true })
map("n", "-f", function()
    require("builtin.cursorline").toggle()
end, { silent = true, nowait = true })
map("n", "\\f", function()
    require("builtin.cursorline").disable()
end, { silent = true, nowait = true })

map("x", "<leader>i", function()
    require("builtin.termtask").cmd_exec("v")
end, { silent = true })
map("n", "<leader>i", function()
    require("builtin.termtask").cmd_exec("")
end, { silent = true })

map("n", "<C-u>", function()
    require("builtin.smooth_scroll").up(vim.wo.scroll, 0, 2)
end, { silent = true })
map("n", "<C-d>", function()
    require("builtin.smooth_scroll").down(vim.wo.scroll, 0, 2)
end, { silent = true })
map("n", "<C-b>", function()
    require("builtin.smooth_scroll").up(vim.wo.scroll * 2, 0, 4)
end, { silent = true })
map("n", "<C-f>", function()
    require("builtin.smooth_scroll").down(vim.wo.scroll * 2, 0, 4)
end, { silent = true })

-- Third-party bundled Vimscript modules (autoload/*.vim)
map("n", "=I", ":call indentline#Enable()<CR>", { silent = true, nowait = true })
map("n", "\\I", ":call indentline#Disable()<CR>", { silent = true, nowait = true })
map("n", "=b", ":call rainbow#load()<CR>", { silent = true, nowait = true })
map("n", "\\b", ":call rainbow#clear()<CR>", { silent = true, nowait = true })
map("n", "<space><space>i", ":call rest#VrcQuery(1)<CR>")
map("n", "<space><space>I", ":call rest#VrcQuery(0)<CR>")

-- Search & replace helpers
map("x", "s", ':<C-u>execute "normal! gv\\"sy"<CR>:%s/\\V<C-r>=escape(@s,\'/\\.\')<CR>/<C-r>=escape(@s,\'/\\.\')<CR>/gn<Left><Left><Left>')
map("n", "gs", ":%s/<C-r>=@/<CR>//gn<Left><Left><Left>")
map("x", "gs", function()
    utils.replace_global(utils.yank_visual_selection())
end)

-- Text objects (builtin + lua/builtin/obj.lua)
map("n", "=e", "gg=G", { silent = true, nowait = true })
map({ "o", "x" }, "ae", ":<C-u>normal! ggVG<CR>", { silent = true })
map("o", "il", ":<C-u>normal! ^v$BE<CR>", { silent = true })
map("x", "il", ":<C-u>normal! ^v$<CR><Left>", { silent = true })
map({ "o", "x" }, "al", ":<C-u>normal! 0v$<CR>", { silent = true })
map({ "o", "x" }, "aa", function()
    require("builtin.obj").get_args("a")
end, { silent = true })
map({ "o", "x" }, "ia", function()
    require("builtin.obj").get_args("i")
end, { silent = true })
map({ "o", "x" }, "ai", function()
    require("builtin.obj").get_indent(0)
end, { silent = true })
map({ "o", "x" }, "ii", function()
    require("builtin.obj").get_indent(1)
end, { silent = true })
map({ "o", "x" }, "ih", function()
    require("builtin.obj").get_synchl("i")
end, { silent = true })
map({ "o", "x" }, "iq", function()
    require("builtin.obj").get_big_word("i")
end, { silent = true })
for _, delim in ipairs({ "/", "-", ".", "*" }) do
    map({ "o", "x" }, "i" .. delim, function()
        require("builtin.obj").get_all_obj("i", delim)
    end, { silent = true })
end
map({ "o", "x" }, "i,", "i<", { silent = true })
map({ "o", "x" }, "a,", "a<", { silent = true })
map({ "o", "x" }, "i;", 'i"', { silent = true })
map({ "o", "x" }, "a;", 'a"', { silent = true })
map({ "o", "x" }, "in", "i{", { silent = true })
map({ "o", "x" }, "an", "a{", { silent = true })

-- Command-line emacs movement
map("c", "<C-a>", "<Home>")
map("c", "<C-e>", "<End>")
map("c", "<C-d>", "<Del>")
map("c", "<C-h>", "<Left>")
map("c", "<C-l>", "<Right>")
map("c", "<C-b>", "<S-Left>")
map("c", "<C-f>", "<S-Right>")

-- Command-line & insert-mode pairing
map("c", "(", function()
    return vim.fn.getcmdtype() == ":" and "()<Left>" or "("
end, { expr = true })
map("c", "[", function()
    return vim.fn.getcmdtype() == ":" and "[]<Left>" or "["
end, { expr = true })
map("c", "{", function()
    return vim.fn.getcmdtype() == ":" and "{}<Left>" or "{"
end, { expr = true })

for _, ch in ipairs({ '"', "`", "'", ">", ")", "}", "]" }) do
    map("c", ch, function()
        return utils.pair_judge(ch, "c")
    end, { expr = true })
end
map("c", "<BS>", function()
    return utils.pair_backspace("c")
end, { expr = true })
map("i", ">", function()
    return utils.pair_judge(">", "i")
end, { expr = true, silent = true })

-- General navigation & editing ergonomics
map("n", "<C-o>", "<C-o>zz")
map("n", "<C-i>", "<C-i>zz")
map("x", "<Tab>", ">gv")
map("x", "<S-Tab>", "<gv")
map("s", "<Tab>", "<C-j>", { remap = true })
map("s", "<S-Tab>", "<C-k>", { remap = true })
map({ "n", "v" }, "gf", "gF")
map("n", "_", ":vsp<CR>:bn<CR>", { silent = true, nowait = true })
map("n", "+", ":sp<CR>:bn<CR>", { silent = true, nowait = true })
map("n", "e", ":edit <C-r>=getcwd()<CR>/")
map("n", "E", ":edit <C-r>=expand('%:p:h')<CR>/")
map("n", "<leader>e", ":edit ~/")
map({ "n", "x" }, "<space>;", ":")
map("x", "<BS>", "d", { silent = true })
map("s", "<BS>", "<Space><BS>", { silent = true })
map("n", "U", function()
    vim.fn.append(vim.fn.line(".") - 1, "")
end, { silent = true, nowait = true })
map("n", "M", function()
    vim.fn.append(vim.fn.line("."), "")
end, { silent = true, nowait = true })
map({ "n", "v" }, "<C-e>", "$", { silent = true })
map("n", "<C-a>", function()
    local ch = vim.fn.getline("."):sub(vim.fn.col("."), vim.fn.col("."))
    if ch >= "0" and ch <= "9" then
        return "<C-a>"
    end
    return "^"
end, { silent = true, expr = true })
map("v", "<C-a>", function()
    if vim.fn.mode() == "v" and vim.fn.line(".") == vim.fn.line("v") then
        return "^"
    end
    return "<C-a>"
end, { silent = true, expr = true })
map("n", "g<C-a>", function()
    local ch = vim.fn.getline("."):sub(vim.fn.col("."), vim.fn.col("."))
    if ch == "9" then
        return "r0"
    end
    local n = tonumber(ch)
    return n and ("r" .. (n + 1)) or ""
end, { silent = true, expr = true })
map("n", "g<C-x>", function()
    local ch = vim.fn.getline("."):sub(vim.fn.col("."), vim.fn.col("."))
    if ch == "0" then
        return "r9"
    end
    local n = tonumber(ch)
    return n and ("r" .. (n - 1)) or ""
end, { silent = true, expr = true })
map("n", "<leader><Space>", utils.add_space, { silent = true })
map("n", "\\u", "<C-w>p<C-u><C-w>p", { silent = true })
map("n", "\\d", "<C-w>p<C-d><C-w>p", { silent = true })
map("n", "R", ":redr!<CR>", { silent = true })
map("n", "S", ":edit <C-r>=expand('%')<CR><CR>", { silent = true })

-- Visual line/block move
map("x", "<Up>", ":move '<-2<CR>gv", { silent = true })
map("x", "<Down>", ":move '>+1<CR>gv", { silent = true })
map("x", "<Right>", "y<C-w>lo<C-[>Vpgv", { silent = true })
map("x", "<Left>", "y<C-w>ho<C-[>Vpgv", { silent = true })
map("x", "<C-j>", ":move '>+1<CR>gv", { silent = true })
map("x", "<C-k>", ":move '<-2<CR>gv", { silent = true })
map("x", "<C-l>", "y<C-w>lo<C-[>Vpgv", { silent = true })
map("x", "<C-h>", "y<C-w>ho<C-[>Vpgv", { silent = true })

-- Open URL & abbreviations inspection
map("n", "gl", utils.goto_link, { silent = true, nowait = true })
map("n", "\\a", ":iabc<CR>")
map("n", "=a", ":ab<CR>")
