local M = {}

local active = false
local active_buf = nil
local match_dict = {}
local last_dict = {}

local function define_hl()
    vim.api.nvim_set_hl(0, "MultCursorHl", { fg = "#1a1b26", bg = "#7da6ff" })
end

local function clear_buf_maps()
    if active_buf and vim.api.nvim_buf_is_valid(active_buf) then
        pcall(vim.keymap.del, "n", "I", { buffer = active_buf })
        pcall(vim.keymap.del, "n", "A", { buffer = active_buf })
    end
    active_buf = nil
end

local function init_cmds()
    active_buf = vim.api.nvim_get_current_buf()
    vim.keymap.set("n", "I", "i", { buffer = active_buf })
    vim.keymap.set("n", "A", "a", { buffer = active_buf })
    local group = vim.api.nvim_create_augroup("MultCursor", { clear = true })
    vim.api.nvim_create_autocmd({ "BufDelete", "BufLeave" }, {
        group = group,
        buffer = active_buf,
        once = true,
        callback = function()
            M.disable()
        end,
    })
    vim.api.nvim_create_autocmd("InsertLeave", {
        group = group,
        buffer = active_buf,
        once = true,
        callback = function()
            M.oper()
        end,
    })
end

function M.oper()
    local old = vim.fn.getpos(".")
    local cur_line = vim.fn.line(".")
    for lnum, val in pairs(match_dict) do
        if lnum ~= cur_line then
            vim.fn.cursor(lnum, val.col)
            vim.cmd("normal! .")
        end
        pcall(vim.fn.matchdelete, val.hl)
    end
    vim.fn.cursor(old[2], old[3])
    clear_buf_maps()
    pcall(vim.api.nvim_clear_autocmds, { group = "MultCursor" })
    last_dict = match_dict
    match_dict = {}
    active = false
end

function M.disable()
    for _, val in pairs(match_dict) do
        pcall(vim.fn.matchdelete, val.hl)
    end
    pcall(vim.api.nvim_clear_autocmds, { group = "MultCursor" })
    clear_buf_maps()
    last_dict = match_dict
    match_dict = {}
    active = false
end

function M.toggle()
    if next(last_dict) == nil and not active then
        print("open select before")
        return
    end
    if active then
        M.disable()
        return
    end
    active = true
    define_hl()
    init_cmds()
    match_dict = {}
    for lnum, val in pairs(last_dict) do
        local col = val.col
        local mid = vim.fn.matchaddpos("MultCursorHl", { { lnum, col, 1 } })
        match_dict[lnum] = { col = col, hl = mid }
    end
end

function M.choose()
    if not active then
        active = true
        match_dict = {}
        last_dict = {}
        define_hl()
        init_cmds()
    end
    local lnum = vim.fn.line(".")
    local col = vim.fn.col(".")
    local existing = match_dict[lnum]
    if existing then
        pcall(vim.fn.matchdelete, existing.hl)
        match_dict[lnum] = nil
        if existing.col == col then
            return
        end
    end
    local mid = vim.fn.matchaddpos("MultCursorHl", { { lnum, col, 1 } })
    match_dict[lnum] = { col = col, hl = mid }
end

return M
