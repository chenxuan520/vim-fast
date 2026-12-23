local M = {}

local function select_range(vmode, lnum, col, count, motion)
    local cur_mode = vim.fn.mode()
    if cur_mode == "v" or cur_mode == "V" or cur_mode == "\22" then
        vim.cmd("normal! \27")
    end
    vim.fn.cursor(lnum, col)
    if count > 0 then
        vim.cmd("normal! " .. vmode .. count .. motion)
    else
        vim.cmd("normal! " .. vmode)
    end
end

local function indent_len(lnum)
    local line = vim.fn.getline(lnum)
    return #(line:match("^%s*") or "")
end

function M.get_indent(model)
    local cur = vim.fn.line(".")
    local total = vim.fn.line("$")
    local base_len = indent_len(cur)

    local start_l = 1
    for i = cur - 1, 1, -1 do
        if indent_len(i) < base_len then
            start_l = i + model
            break
        end
    end

    local end_l = total
    for i = cur + 1, total do
        if indent_len(i) < base_len then
            end_l = i - model
            break
        end
    end

    if end_l < start_l then
        return
    end
    select_range("V", start_l, 1, end_l - start_l, "j")
end

function M.get_synchl()
    local lnum = vim.fn.line(".")
    local col = vim.fn.col(".")
    local stack = vim.fn.synstack(lnum, col)
    if #stack == 0 then
        return
    end
    local hl = stack[#stack]

    local start_c = col
    while start_c > 1 do
        local st = vim.fn.synstack(lnum, start_c - 1)
        if #st == 0 or st[#st] ~= hl then
            break
        end
        start_c = start_c - 1
    end

    local max_col = #vim.fn.getline(lnum)
    local end_c = col
    while end_c < max_col do
        local st = vim.fn.synstack(lnum, end_c + 1)
        if #st == 0 or st[#st] ~= hl then
            break
        end
        end_c = end_c + 1
    end

    select_range("v", lnum, start_c, end_c - start_c, "l")
end

function M.get_args(model)
    local lnum = vim.fn.line(".")
    local col = vim.fn.col(".")
    local line = vim.fn.getline(".")

    local begin_ch, pos0 = nil, nil
    local depth = 0
    for i = col, 1, -1 do
        local ch = line:sub(i, i)
        if ch == ")" then
            depth = depth + 1
        elseif ch == "(" then
            if depth > 0 then
                depth = depth - 1
            else
                begin_ch = ch
                pos0 = i
                break
            end
        elseif ch == "," and depth == 0 then
            begin_ch = ch
            pos0 = i
            break
        end
    end

    local pos1 = nil
    depth = 0
    for i = col + 1, #line do
        local ch = line:sub(i, i)
        if ch == "(" then
            depth = depth + 1
        elseif ch == ")" then
            if depth > 0 then
                depth = depth - 1
            else
                pos1 = i
                break
            end
        elseif ch == "," and depth == 0 then
            pos1 = i
            break
        end
    end

    if not pos0 or not pos1 then
        return
    end

    if model == "i" then
        pos0 = pos0 + 1
        pos1 = pos1 - 1
    else
        if begin_ch == "(" then
            pos0 = pos0 + 1
        else
            pos1 = pos1 - 1
        end
    end

    if pos1 < pos0 then
        return
    end
    select_range("v", lnum, pos0, pos1 - pos0, "l")
end

local function is_bigword_char(ch)
    return ch:match("^[%w_%-]$") ~= nil
end

function M.get_big_word()
    local lnum = vim.fn.line(".")
    local col = vim.fn.col(".")
    local line = vim.fn.getline(".")
    if #line == 0 or not is_bigword_char(line:sub(col, col)) then
        return
    end

    local start_c = col
    while start_c > 1 and is_bigword_char(line:sub(start_c - 1, start_c - 1)) do
        start_c = start_c - 1
    end

    local end_c = col
    while end_c < #line and is_bigword_char(line:sub(end_c + 1, end_c + 1)) do
        end_c = end_c + 1
    end

    select_range("v", lnum, start_c, end_c - start_c, "l")
end

function M.get_all_obj(_, delim)
    local lnum = vim.fn.line(".")
    local col = vim.fn.col(".")
    local line = vim.fn.getline(".")
    if #line == 0 or line:sub(col, col) == delim then
        return
    end

    local start_c = col
    while start_c > 1 and line:sub(start_c - 1, start_c - 1) ~= delim do
        start_c = start_c - 1
    end

    local end_c = col
    while end_c < #line and line:sub(end_c + 1, end_c + 1) ~= delim do
        end_c = end_c + 1
    end

    select_range("v", lnum, start_c, end_c - start_c, "l")
end

return M
