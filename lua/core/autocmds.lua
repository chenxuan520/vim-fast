local utils = require("core.utils")
local menu = require("core.menu")

local read_post = vim.api.nvim_create_augroup("ReadPost", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
    group = read_post,
    pattern = { "java", "c", "cpp" },
    callback = function()
        vim.bo.commentstring = "// %s"
    end,
})

vim.api.nvim_create_autocmd("TermOpen", {
    group = read_post,
    pattern = "*",
    callback = function()
        if vim.bo.buftype == "terminal" then
            vim.wo.relativenumber = false
            vim.wo.number = false
            vim.cmd("startinsert")
        end
    end,
})

vim.api.nvim_create_autocmd("WinEnter", {
    group = read_post,
    pattern = "*",
    callback = function()
        if vim.bo.buftype == "terminal" and vim.fn.exists(":Termdebug") == 0 then
            local keys = vim.api.nvim_replace_termcodes("i<Esc><Esc>", true, false, true)
            vim.api.nvim_feedkeys(keys, "n", false)
        end
    end,
})

vim.api.nvim_create_autocmd("TermClose", {
    group = read_post,
    pattern = "*",
    callback = function()
        if vim.g.nvim_term_open == nil then
            local keys = vim.api.nvim_replace_termcodes("i<Esc><Esc>", true, false, true)
            vim.api.nvim_feedkeys(keys, "n", false)
        else
            vim.g.nvim_term_open = nil
        end
    end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
    group = read_post,
    pattern = "*",
    callback = function()
        local mark = vim.fn.line([['"]])
        if mark > 1 and mark <= vim.fn.line("$") then
            vim.cmd([[normal! g'"]])
            vim.cmd("normal! zz")
        end
    end,
})

vim.api.nvim_create_autocmd("BufDelete", {
    group = read_post,
    pattern = "*",
    callback = function(ev)
        utils.record_recent_close(ev.buf)
    end,
})

vim.api.nvim_create_autocmd("MenuPopup", {
    group = read_post,
    pattern = "*",
    callback = function()
        menu.refresh()
    end,
})

-- Insert template code for new files
local pre_code = vim.api.nvim_create_augroup("PreCode", { clear = true })
local template_exts = { cpp = true, cc = true, hpp = true, h = true }
vim.api.nvim_create_autocmd("BufNewFile", {
    group = pre_code,
    pattern = { "*.cpp", "*.cc", "*.go", "*.py", "*.sh", "*.hpp", "*.h", "*.html", ".config.vim", "CMakeLists.txt" },
    callback = function()
        local ext = vim.fn.expand("%:e")
        if template_exts[ext] then
            require("builtin.precode").create_code()
        elseif vim.fn.exists("*VimFastSetPreCode") == 1 then
            vim.fn.VimFastSetPreCode()
        end
    end,
})

-- REST client buffers
local restful = vim.api.nvim_create_augroup("restful", { clear = true })
vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
    group = restful,
    pattern = "*.rest",
    callback = function()
        pcall(vim.fn["rest#Able"])
    end,
})
