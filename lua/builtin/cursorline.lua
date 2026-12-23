local M = {}

local timer_id = nil
local delay = 50

local function define_highlight()
    if vim.g.cursorword_highlight == 0 then
        return
    end
    vim.api.nvim_set_hl(0, "CursorWord0", { underline = true })
    local cl = vim.api.nvim_get_hl(0, { name = "CursorLine", link = false })
    vim.api.nvim_set_hl(0, "CursorWord1", {
        underline = true,
        bg = cl.bg,
        ctermbg = cl.ctermbg,
    })
end

local function clear_window_match()
    if vim.w.cursorword_match == 1 then
        pcall(vim.fn.matchdelete, vim.w.cursorword_id0)
        pcall(vim.fn.matchdelete, vim.w.cursorword_id1)
    end
    vim.w.cursorword_match = 0
end

function M.matchadd(insert_flag)
    if (vim.g.cursorword_highlight or 0) == 0 then
        define_highlight()
        vim.g.cursorword_highlight = 1
    end

    local b_val = vim.b.cursorword
    local g_val = vim.g.cursorword
    local enabled = (b_val ~= nil and b_val ~= 0) or (b_val == nil and (g_val == nil or g_val ~= 0))
    if not enabled and vim.w.cursorword_match ~= 1 then
        return
    end

    local mode = vim.fn.mode()
    local shift = ((insert_flag ~= nil and insert_flag ~= 0) or mode == "i" or mode == "R") and vim.fn.col(".") > 1
    local offset = shift and 1 or 0
    local line = vim.fn.getline(".")
    local linenr = vim.fn.line(".")
    local col = vim.fn.col(".") - offset

    local left = vim.fn.matchstr(line:sub(1, col), "\\k*$")
    local right = vim.fn.matchstr(line:sub(col), "^\\k*"):sub(2)
    local word = left .. right

    local prev = vim.w.cursorword_state
    if prev and prev[1] == linenr and prev[2] == word and prev[3] == enabled then
        return
    end
    vim.w.cursorword_state = { linenr, word, enabled }

    clear_window_match()
    vim.w.cursorword_stop = 0

    local alphabets = "^[\\x00-\\x7f\\xb5\\xc0-\\xd6\\xd8-\\xf6\\xf8-\\u01bf\\u01c4-\\u02af\\u0370-\\u0373\\u0376\\u0377\\u0386-\\u0481\\u048a-\\u052f]\\+$"
    if
        not enabled
        or word == ""
        or (#word ~= vim.fn.strchars(word) and vim.fn.match(word, alphabets) == -1)
        or #word > 1000
    then
        return
    end

    local pattern = "\\<" .. vim.fn.escape(word, '~"\\.^$[]*') .. "\\>"
    local cl_group = vim.wo.cursorline and "CursorWord1" or "CursorWord0"
    vim.w.cursorword_id0 = vim.fn.matchadd("CursorWord0", pattern, -100)
    vim.w.cursorword_id1 = vim.fn.matchadd(cl_group, "\\%" .. linenr .. "l" .. pattern, -100)
    vim.w.cursorword_match = 1
end

function M.cursor_moved()
    clear_window_match()
    if timer_id then
        vim.fn.timer_stop(timer_id)
    end
    timer_id = vim.fn.timer_start(delay, function()
        M.matchadd()
    end)
end

function M.enable()
    delay = vim.g.cursorline_delay ~= nil and vim.g.cursorline_delay or 50
    local group = vim.api.nvim_create_augroup("cursorline", { clear = true })
    vim.api.nvim_create_autocmd("CursorMoved", {
        group = group,
        callback = function()
            if delay > 0 then
                M.cursor_moved()
            else
                M.matchadd()
            end
        end,
    })
end

function M.disable()
    clear_window_match()
    vim.w.cursorword_stop = 0
    if timer_id then
        vim.fn.timer_stop(timer_id)
        timer_id = nil
    end
    pcall(vim.api.nvim_clear_autocmds, { group = "cursorline" })
end

function M.toggle()
    local stopped = vim.w.cursorword_stop or 0
    delay = vim.g.cursorline_delay ~= nil and vim.g.cursorline_delay or 50
    if stopped == 1 then
        local group = vim.api.nvim_create_augroup("cursorline", { clear = true })
        vim.api.nvim_create_autocmd("CursorMoved", {
            group = group,
            callback = function()
                M.matchadd()
            end,
        })
        vim.w.cursorword_stop = 0
    else
        pcall(vim.api.nvim_clear_autocmds, { group = "cursorline" })
        vim.w.cursorword_stop = 1
    end
    if vim.w.cursorword_match ~= 1 then
        M.matchadd()
    end
end

return M
