local M = {}

local hunk_regex = "^@@ %-(%d+),?(%d*) %+(%d+),?(%d*) @@"
local sign_group_name = "gutter"
local signs_defined = false

-- 按 buffer 记录 Git diff 状态：{ [buf] = { lines = {}, hunks = {}, hl_ids = {}, active = bool } }
local buf_state = {}

local function get_state(buf)
    buf = buf or vim.api.nvim_get_current_buf()
    if not buf_state[buf] then
        buf_state[buf] = {
            lines = {},
            hunks = {},
            hl_ids = {},
            active = false,
        }
    end
    return buf_state[buf], buf
end

local function ensure_saved()
    if vim.bo.modified then
        local ans = vim.fn.input("not save the buffer,save buffer?(y/n):")
        if ans:lower() == "y" then
            vim.cmd("write")
            return true
        end
        print("\nnot save buffer,exit the operator")
        return false
    end
    return true
end

local function define_signs()
    if signs_defined then
        return
    end
    signs_defined = true
    vim.api.nvim_set_hl(0, "GitGutterAdd", { fg = "#b9f27c" })
    vim.api.nvim_set_hl(0, "GitGutterDelete", { fg = "#ff7a93" })
    vim.api.nvim_set_hl(0, "GitGutterChange", { fg = "#7da6ff" })
    vim.fn.sign_define({
        { name = "gitadd", text = "+", texthl = "GitGutterAdd" },
        { name = "gitdelete", text = "-", texthl = "GitGutterDelete" },
        { name = "gitchange", text = "~", texthl = "GitGutterChange" },
    })
end

local function parse_hunk(line)
    local old_l, old_c, new_l, new_c = line:match(hunk_regex)
    if not old_l then
        return nil
    end
    return {
        old_line = tonumber(old_l),
        old_change = old_c == "" and 1 or tonumber(old_c),
        new_line = tonumber(new_l),
        new_change = new_c == "" and 1 or tonumber(new_c),
    }
end

local function clear_hl(st)
    for _, mid in ipairs(st.hl_ids) do
        pcall(vim.fn.matchdelete, mid)
    end
    st.hl_ids = {}
end

local function clear_signs(st, buf)
    vim.fn.sign_unplace(sign_group_name, { buffer = buf })
    st.lines = {}
    st.hunks = {}
end

local function place_signs(buf, hunk)
    local name, count
    if hunk.new_change > hunk.old_change then
        name = "gitadd"
        count = hunk.new_change
    elseif hunk.new_change == hunk.old_change then
        name = "gitchange"
        count = hunk.new_change
    else
        name = "gitdelete"
        count = hunk.new_change == 0 and 1 or hunk.new_change
    end

    for i = 0, count - 1 do
        local lnum = math.max(1, hunk.new_line + i)
        vim.fn.sign_place(0, sign_group_name, name, buf, { lnum = lnum, priority = 1 })
    end
end

local function place_hl(st, hunk)
    local start_l = math.max(1, hunk.new_line)
    local end_l = hunk.new_change == 0 and start_l or (hunk.new_line + hunk.new_change - 1)
    local hl_group
    if hunk.new_change > hunk.old_change then
        hl_group = "DiffAdd"
    elseif hunk.new_change == hunk.old_change then
        hl_group = "DiffChange"
    else
        hl_group = "DiffDelete"
    end

    local cur = start_l
    while cur <= end_l do
        local chunk = {}
        for l = cur, math.min(cur + 7, end_l) do
            table.insert(chunk, l)
        end
        local mid = vim.fn.matchaddpos(hl_group, chunk)
        table.insert(st.hl_ids, mid)
        cur = cur + 8
    end
end

function M.enable()
    if not ensure_saved() then
        return
    end
    local st, buf = get_state()
    clear_signs(st, buf)
    clear_hl(st)

    local sign_show = (vim.g.gitgutter_sign_able == nil) or (vim.g.gitgutter_sign_able ~= 0)
    local hl_show = (vim.g.gitgutter_highlight_able == nil) or (vim.g.gitgutter_highlight_able ~= 0)
    define_signs()

    local path = vim.fn.resolve(vim.fn.expand("%:p"))
    local raw = vim.fn.system("git diff -U0 " .. vim.fn.shellescape(path))
    if vim.v.shell_error ~= 0 then
        vim.notify("get git status wrong, please check .git dir", vim.log.levels.WARN)
        return
    end

    for _, line in ipairs(vim.split(raw, "\n", { plain = true })) do
        if line:sub(1, 2) == "@@" then
            local hunk = parse_hunk(line)
            if hunk then
                table.insert(st.lines, hunk.new_line)
                table.insert(st.hunks, hunk)
                if sign_show then
                    place_signs(buf, hunk)
                end
                if hl_show then
                    place_hl(st, hunk)
                end
            end
        end
    end

    local group = vim.api.nvim_create_augroup("GitGutterCmd_" .. buf, { clear = true })
    vim.api.nvim_create_autocmd("BufWritePost", {
        group = group,
        buffer = buf,
        callback = M.enable,
    })
    vim.api.nvim_create_autocmd("BufWipeout", {
        group = group,
        buffer = buf,
        once = true,
        callback = function()
            buf_state[buf] = nil
            pcall(vim.api.nvim_del_augroup_by_name, "GitGutterCmd_" .. buf)
        end,
    })
    st.active = true
end

function M.disable()
    local st, buf = get_state()
    clear_signs(st, buf)
    clear_hl(st)
    if st.active then
        pcall(vim.api.nvim_del_augroup_by_name, "GitGutterCmd_" .. buf)
    else
        print("gitgutter not open yet")
    end
    st.active = false
end

function M.diff()
    if not ensure_saved() then
        return
    end
    local st = get_state()
    if #st.lines == 0 then
        print("git gutter not open yet")
        return
    end

    local now_line = vim.fn.line(".")
    local path = vim.fn.resolve(vim.fn.expand("%:p"))
    local lines = vim.split(vim.fn.system("git diff -U0 " .. vim.fn.shellescape(path)), "\n", { plain = true })

    local i = 1
    while i <= #lines do
        local hunk = parse_hunk(lines[i])
        if hunk and hunk.new_line <= now_line and (hunk.new_line + hunk.new_change) >= now_line then
            local chunks = { { lines[i] .. "\n", "GitGutterChange" } }
            local j = i + 1
            while j <= #lines do
                local l = lines[j]
                if parse_hunk(l) then
                    break
                end
                local hl = "GitGutterChange"
                if l:sub(1, 1) == "+" then
                    hl = "GitGutterAdd"
                elseif l:sub(1, 1) == "-" then
                    hl = "GitGutterDelete"
                end
                table.insert(chunks, { l .. "\n", hl })
                j = j + 1
            end
            vim.api.nvim_echo(chunks, false, {})
            return
        end
        i = i + 1
    end
    print("not match result")
end

function M.recover()
    if not ensure_saved() then
        return
    end
    local now_line = vim.fn.line(".")
    local path = vim.fn.resolve(vim.fn.expand("%:p"))
    local lines = vim.split(vim.fn.system("git diff -U0 " .. vim.fn.shellescape(path)), "\n", { plain = true })

    local i = 1
    while i <= #lines do
        local hunk = parse_hunk(lines[i])
        if hunk and hunk.new_line <= now_line and (hunk.new_line + hunk.new_change) >= now_line then
            if hunk.new_change > 0 then
                vim.fn.deletebufline(vim.fn.bufnr(), hunk.new_line, hunk.new_line + hunk.new_change - 1)
            end
            local restore = {}
            local offset = hunk.new_change ~= 0 and -1 or 0
            local j = i + 1
            while j <= #lines do
                local l = lines[j]
                if parse_hunk(l) or l:sub(1, 1) ~= "-" then
                    break
                end
                table.insert(restore, l:sub(2))
                j = j + 1
            end
            vim.fn.append(hunk.new_line + offset, restore)
            vim.cmd("write")
            M.enable()
            return
        end
        i = i + 1
    end
    print("not match result")
end

function M.fold_expr()
    local st = get_state()
    local lnum = vim.v.lnum
    for _, hunk in ipairs(st.hunks) do
        local start_l = hunk.new_line
        local end_l = hunk.new_change == 0 and start_l or (hunk.new_line + hunk.new_change - 1)
        if lnum >= start_l and lnum <= end_l then
            return 0
        end
    end
    return 1
end

function M.fold()
    local st = get_state()
    if #st.hunks == 0 then
        print("gitgutter not open yet")
        return
    end
    vim.wo.foldmethod = "expr"
    vim.wo.foldenable = true
    vim.wo.foldexpr = "v:lua.require('builtin.gutter').fold_expr()"
end

function M.change_turn(direct, now)
    local st = get_state()
    if not st.active then
        M.enable()
    end
    if #st.lines == 0 then
        print("no change list")
        return
    end

    now = now or vim.fn.line(".")
    if direct == 1 then
        if now >= st.lines[#st.lines] then
            print("the last,again from first")
            vim.fn.cursor(st.lines[1], 0)
            return
        end
        for _, l in ipairs(st.lines) do
            if l > now then
                vim.fn.cursor(l, 0)
                return
            end
        end
    elseif direct == 0 then
        if now <= st.lines[1] then
            print("the first,again from last")
            vim.fn.cursor(st.lines[#st.lines], 0)
            return
        end
        for idx = #st.lines, 1, -1 do
            if st.lines[idx] < now then
                vim.fn.cursor(st.lines[idx], 0)
                return
            end
        end
    else
        print("undefine direct")
    end
end

return M
