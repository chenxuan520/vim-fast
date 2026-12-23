local M = {}

-- 最近关闭文件记录（按完整路径索引）
M.recent_close = {}

-- :Check 定时刷新句柄
local update_timer = nil

-- lazygit/lf 终端打开文件状态
local shell_open_file = nil
local shell_open_env = nil

-- 命令行与插入模式自动配对表
local pair_map = {
    ["("] = ")",
    ["["] = "]",
    ["{"] = "}",
    ['"'] = '"',
    ["'"] = "'",
    ["<"] = ">",
    ["`"] = "`",
}

function M.change_buffer(direct)
    if vim.bo.buftype ~= "" or vim.bo.filetype == "netrw" then
        vim.api.nvim_err_writeln("buftype is " .. vim.bo.buftype .. " cannot be change")
        return
    end
    local cmd = direct == "n" and "bnext" or "bprevious"
    vim.cmd(cmd)
    local guard = 0
    local max_steps = #vim.api.nvim_list_bufs() + 1
    while vim.bo.buftype ~= "" and guard < max_steps do
        vim.cmd(cmd)
        guard = guard + 1
    end
end

function M.close_buf()
    if vim.bo.buftype ~= "" or vim.bo.filetype == "netrw" then
        vim.cmd("bdelete")
        return
    end

    local buf_now = vim.fn.bufnr()
    local jl = vim.fn.getjumplist()
    local jumps = jl[1] or {}
    local idx = (jl[2] or 0) -- 跳转表索引从 0 开始，上一项对应 Lua 数组的 idx 位置

    while idx >= 1 do
        local entry = jumps[idx]
        if entry then
            local last_nr = entry.bufnr
            if
                buf_now ~= last_nr
                and vim.fn.bufloaded(last_nr) == 1
                and vim.fn.getbufvar(last_nr, "&buftype") == ""
            then
                vim.cmd("buffer " .. last_nr)
                pcall(vim.cmd, "bdelete " .. buf_now)
                return
            end
        end
        idx = idx - 1
    end

    vim.cmd("bprevious")
    local guard = 0
    local max_steps = #vim.api.nvim_list_bufs() + 1
    while vim.bo.buftype ~= "" and guard < max_steps do
        vim.cmd("bprevious")
        guard = guard + 1
    end
    vim.cmd("bdelete " .. buf_now)
end

function M.ctrl_b()
    if vim.fn.pumvisible() == 1 then
        return "<C-n>"
    end
    local col = vim.fn.col(".")
    local line = vim.fn.getline(".")
    if col >= 2 and line:sub(col - 1, col - 1) == "\t" then
        return string.rep("<BS>", col)
    end
    return "<C-o>b"
end

function M.record_recent_close(buf)
    buf = buf or vim.api.nvim_get_current_buf()
    local path = vim.api.nvim_buf_get_name(buf)
    if path ~= "" and vim.bo[buf].buftype == "" then
        local pos = vim.api.nvim_buf_get_mark(buf, '"')
        local lnum = (pos[1] > 0) and pos[1] or vim.fn.line(".")
        local col = (pos[1] > 0) and (pos[2] + 1) or vim.fn.col(".")
        M.recent_close[path] = {
            lnum = lnum,
            col = col,
            text = "close at " .. os.date("%H:%M"),
            time = os.time(),
        }
    end
end

function M.open_recent_close()
    local list = {}
    for filename, info in pairs(M.recent_close) do
        table.insert(list, {
            filename = filename,
            lnum = info.lnum,
            col = info.col,
            text = info.text,
            time = info.time,
        })
    end
    table.sort(list, function(a, b)
        return a.time > b.time
    end)
    vim.fn.setqflist(list, "r")
    vim.cmd("copen")
end

function M.find_tags(word)
    local list = vim.fn.taglist(word)
    if #list == 1 then
        return "<C-]>"
    end
    return ":ts " .. word .. "<CR>"
end

function M.create_tags(arg, in_pwd)
    if vim.g.tag_file then
        vim.opt.tags:remove(vim.g.tag_file)
    end
    vim.g.tag_file = in_pwd and "./tags" or vim.fn.tempname()
    local lang_arg = (arg and arg ~= "") and (" --languages=" .. arg) or ""
    local dir = require("builtin.termtask").get_dir()
    local cmd = string.format("ctags -f %s%s --tag-relative=no -R %s", vim.g.tag_file, lang_arg, dir)

    vim.fn.jobstart(cmd, {
        on_stderr = function(_, data)
            if data and data[1] and data[1] ~= "" then
                vim.api.nvim_err_writeln(table.concat(data, "\n"))
            end
        end,
        on_exit = function(_, code)
            if code == 0 then
                vim.notify("tag create success", vim.log.levels.INFO)
            else
                vim.notify(tostring(code) .. " create tag wrong", vim.log.levels.ERROR)
            end
        end,
    })
    vim.opt.tags:append(vim.g.tag_file)
end

function M.open_terminal_tool(cmd, env_name)
    vim.cmd("tabedit")
    if not shell_open_file or vim.fn.getenv(env_name) == vim.NIL then
        shell_open_file = vim.fn.tempname()
        shell_open_env = env_name
        vim.fn.setenv(env_name, shell_open_file)
    end

    vim.fn.termopen(cmd, {
        on_exit = function()
            pcall(vim.cmd, "bdelete")
            local need_close_tab = true
            for _, info in ipairs(vim.fn.getbufinfo()) do
                if info.name ~= "" then
                    need_close_tab = false
                    break
                end
            end
            if need_close_tab then
                pcall(vim.cmd, "tabclose")
            end

            if
                shell_open_file
                and shell_open_env
                and vim.fn.filereadable(vim.fn.expand(shell_open_file)) == 1
                and vim.fn.getenv(shell_open_env) == shell_open_file
            then
                vim.fn.setenv(shell_open_env, vim.NIL)
                for _, line in ipairs(vim.fn.readfile(shell_open_file)) do
                    local parts = vim.split(line, "%s+", { trimempty = true })
                    local file = parts[1]
                    if file then
                        if vim.fn.filereadable(file) == 1 then
                            vim.cmd("edit " .. vim.fn.fnameescape(file))
                        elseif vim.fn.isdirectory(file) == 1 then
                            vim.cmd("cd " .. vim.fn.fnameescape(file))
                        end
                        local lnum = tonumber(parts[2])
                        if lnum and lnum ~= 1 then
                            vim.fn.cursor(lnum, 0)
                        end
                    end
                end
            end
        end,
    })
end

function M.binary_edit(args)
    local path = vim.fn.expand("%:p")
    if path == "" or vim.fn.filereadable(path) == 0 then
        print("not a readable file")
        return
    end
    local sample = table.concat(vim.fn.readfile(path, "b", 5), "\n")
    if vim.fn.match(sample, "[\\x00-\\x08\\x10-\\x1a\\x1c-\\x1f]\\{2,}") == -1 then
        print("not a bin file")
        return
    end
    if vim.bo.readonly then
        vim.cmd("edit ++bin " .. vim.fn.fnameescape(path))
    end
    vim.bo.binary = true
    if vim.fn.executable("xxd") == 0 then
        vim.api.nvim_err_writeln("xxd not find,install it first")
        return
    end
    print("transform...please wait...")
    local xxd_cmd = "%!xxd " .. (args or "")
    pcall(vim.cmd, xxd_cmd)
    vim.bo.modified = false
    vim.cmd("redraw!")

    local buf = vim.api.nvim_get_current_buf()
    local group = vim.api.nvim_create_augroup("Binrary", { clear = true })
    local saved_pos = nil

    vim.api.nvim_create_autocmd("BufWritePre", {
        group = group,
        buffer = buf,
        callback = function()
            saved_pos = vim.fn.getcurpos()
            pcall(vim.cmd, "%!xxd -r")
        end,
    })
    vim.api.nvim_create_autocmd("BufWritePost", {
        group = group,
        buffer = buf,
        callback = function()
            pcall(vim.cmd, xxd_cmd)
            if saved_pos then
                vim.fn.cursor(saved_pos[2], saved_pos[3])
            end
        end,
    })
    vim.api.nvim_create_autocmd("BufDelete", {
        group = group,
        buffer = buf,
        callback = function()
            pcall(vim.api.nvim_del_augroup_by_id, group)
        end,
    })
end

function M.qf_popup()
    local dict = vim.fn.getqflist({ all = 1 })
    local pos = dict.idx or 0
    local items = dict.items or {}
    local total = #items
    if total == 0 or pos < 1 or not items[pos] or (pos == 1 and items[pos].lnum == 0) then
        vim.cmd("cclose")
        return
    end
    local lines = { items[pos].text }
    local i = pos + 1
    while i <= total and items[i].lnum == 0 do
        table.insert(lines, items[i].text)
        i = i + 1
    end
    if #lines > 1 then
        table.remove(lines)
    end
    vim.lsp.util.open_floating_preview(lines, "plaintext", {
        border = "rounded",
        focus = false,
    })
end

function M.indent_set()
    local cur = vim.fn.line(".")
    local cur_indent = vim.fn.getline(cur):match("^%s*") or ""
    local next_indent = cur_indent
    for _, l in ipairs(vim.fn.getline(cur + 1, vim.fn.line("$"))) do
        local ind = l:match("^%s*") or ""
        if ind ~= cur_indent then
            next_indent = ind
            break
        end
    end
    if cur_indent:sub(1, 1) == " " or next_indent:sub(1, 1) == " " then
        vim.bo.expandtab = true
        vim.bo.shiftwidth = math.abs(#cur_indent - #next_indent)
    end
    print("indent ok")
end

function M.replace_global(str)
    local esc = function(s)
        return vim.fn.escape(s, '."')
    end
    local escaped_src = esc(str)
    local target = vim.fn.input("replace " .. str .. " to:", str)
    if target == "" then
        return
    end
    local escaped_dst = esc(target)
    local sed = vim.fn.has("macunix") == 1 and "gsed" or "sed"
    local cmd = string.format(
        'find . -path "./.git" -prune -o -type f -exec %s -i "s|%s|%s|g" {} +',
        sed,
        escaped_src,
        escaped_dst
    )
    print(vim.fn.system(cmd))
    vim.cmd("edit " .. vim.fn.fnameescape(vim.fn.expand("%")))
end

function M.pair_judge(ch, mode)
    if mode == "c" and vim.fn.getcmdtype() ~= ":" then
        return ch
    end
    local next_ch
    if mode ~= "c" then
        local col = vim.fn.col(".")
        next_ch = vim.fn.getline("."):sub(col, col)
    else
        local pos = vim.fn.getcmdpos()
        next_ch = vim.fn.getcmdline():sub(pos, pos)
    end
    if ch == '"' or ch == "'" or ch == "`" then
        if next_ch ~= ch then
            return ch .. ch .. "<Left>"
        end
    end
    if next_ch == ch then
        return "<Right>"
    end
    return ch
end

function M.pair_backspace(mode)
    local left_ch, right_ch
    if mode ~= "c" then
        local line = vim.fn.getline(".")
        local col = vim.fn.col(".")
        right_ch = line:sub(col, col)
        left_ch = col > 1 and line:sub(col - 1, col - 1) or ""
    else
        local line = vim.fn.getcmdline()
        local pos = vim.fn.getcmdpos()
        right_ch = line:sub(pos, pos)
        left_ch = pos > 1 and line:sub(pos - 1, pos - 1) or ""
    end
    if pair_map[left_ch] and pair_map[left_ch] == right_ch then
        return "<Right><BS><BS>"
    end
    return "<BS>"
end

function M.add_space()
    vim.cmd("normal! i ")
    vim.cmd("redraw")
    local ch = vim.fn.nr2char(vim.fn.getchar())
    while ch == " " do
        vim.cmd("normal! i ")
        vim.cmd("redraw")
        ch = vim.fn.nr2char(vim.fn.getchar())
    end
    vim.fn.feedkeys(ch, "im")
end

function M.toggle_check_timer(delay_arg)
    vim.bo.readonly = true
    local delay = tonumber(delay_arg) or 1000
    if not update_timer then
        update_timer = vim.fn.timer_start(delay, function()
            vim.cmd("checktime")
            vim.cmd("normal! Gzz")
        end, { ["repeat"] = -1 })
        print("check begin")
    else
        vim.fn.timer_stop(update_timer)
        update_timer = nil
        vim.bo.readonly = false
        print("check stop")
    end
end

function M.goto_link()
    local line = vim.fn.getline(".")
    local col = vim.fn.col(".")
    local match = vim.fn.matchstrpos(line, "https*://\\S[^][(){}]*", 0)
    local link = match[1]
    while match[1] ~= "" and (match[2] > col or match[3] < col) do
        match = vim.fn.matchstrpos(line, "https*://\\S[^][(){}]*", match[3])
    end
    if match[1] ~= "" then
        link = match[1]
    end
    local browser = vim.g.default_browser or "firefox"
    if link ~= "" then
        vim.fn.jobstart(browser .. " " .. link)
    else
        print("cannot find link")
    end
end

function M.yank_visual_selection()
    local mode = vim.fn.mode()
    if mode == "v" or mode == "V" or mode == "\22" then
        vim.cmd('normal! "sy')
    else
        vim.cmd('normal! gv"sy')
    end
    return vim.fn.getreg("s")
end

function M.get_select_area()
    local text = M.yank_visual_selection()
    local quote = "'"
    if text:find(quote, 1, true) then
        quote = '"'
    end
    return quote .. text .. quote
end

return M
