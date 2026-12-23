local utils = require("core.utils")
local cmd = vim.api.nvim_create_user_command

-- Ctags commands
cmd("TagCreate", function(opts)
    utils.create_tags(opts.args, false)
end, { nargs = "?" })

cmd("TagPwd", function(opts)
    utils.create_tags(opts.args, true)
end, { nargs = "?" })

cmd("TagKind", function()
    print(vim.fn.system("ctags --list-maps"))
end, { nargs = 0 })

cmd("TagFind", function(opts)
    vim.cmd("ts /" .. opts.args)
end, { nargs = 1, complete = "tag" })

cmd("TagSave", function(opts)
    if vim.g.tag_file and vim.fn.filereadable(vim.g.tag_file) == 1 then
        vim.fn.system("cp " .. vim.fn.shellescape(vim.g.tag_file) .. " " .. vim.fn.shellescape(opts.args))
    end
end, { nargs = 1, complete = "file" })

-- Diff commands
cmd("Diff", function(opts)
    vim.cmd("vert diffsplit " .. vim.fn.fnameescape(opts.args))
end, { nargs = 1, bang = true, complete = "file" })

cmd("Remote", "diffget RE", { nargs = 0 })
cmd("Base", "diffget BA", { nargs = 0 })
cmd("Local", "diffget LO", { nargs = 0 })

-- Binary file editing
cmd("Binrary", function(opts)
    utils.binary_edit(opts.args)
end, { nargs = "?" })

-- Termtask commands (lua/builtin/termtask.lua)
cmd("TaskRun", function(opts)
    require("builtin.termtask").task_run(opts.args)
end, {
    nargs = "?",
    complete = function(arglead)
        return require("builtin.termtask").task_list(arglead)
    end,
})

cmd("TaskList", function()
    print(vim.inspect(require("builtin.termtask").task_list("")))
end, { nargs = 0 })

cmd("TaskLoad", function()
    require("builtin.termtask").task_run("")
end, { nargs = 0 })

-- File system commands
cmd("Pwd", function()
    print(vim.fn.expand("%:p"))
end, { nargs = 0, bang = true })

cmd("Reload", function(opts)
    vim.cmd("edit " .. opts.args .. " " .. vim.fn.fnameescape(vim.fn.expand("%")))
end, { nargs = "?", bang = true })

cmd("Delete", function()
    local file = vim.fn.expand("%")
    if vim.fn.filereadable(file) == 1 then
        vim.cmd("write")
        vim.fn.delete(file)
        utils.close_buf()
        vim.cmd("bnext")
    end
end, { nargs = 0, bang = true })

cmd("Rename", function(opts)
    local old = vim.fn.expand("%")
    vim.cmd("file " .. vim.fn.fnameescape(opts.args))
    vim.cmd("write" .. (opts.bang and "!" or ""))
    vim.fn.delete(old)
end, { nargs = 1, bang = true, complete = "file" })

cmd("Mkdir", function(opts)
    print(vim.fn.mkdir(opts.args))
end, { nargs = 1, bang = true, complete = "file" })

cmd("Rmdir", function(opts)
    print(vim.fn.delete(opts.args, "d"))
end, { nargs = 1, bang = true, complete = "file" })

cmd("Write", function()
    vim.fn.mkdir(vim.fn.expand("%:p:h"), "p")
    vim.cmd("write!")
end, { nargs = 0, bang = true })

-- Auto-reload timer command
cmd("Check", function(opts)
    utils.toggle_check_timer(opts.args)
end, { nargs = "?", bang = true })

-- Command-line and insert-mode abbreviations
vim.cmd([[
    cab TagSave TagSave <c-r>=v:lua.require('builtin.termtask').get_dir()<cr>/tags
    cab <expr> Diff "Diff ".expand('%:p:h')."/"
    cab pyj !python3 -m json.tool
    cab w!! call SaveAsRoot()
    cab <expr> cdn getcmdtype() == ':' ? "cd ".expand('%:p:h') : "cdn"
    cab <expr> cdr getcmdtype() == ':' ? "cd ".v:lua.require('builtin.termtask').get_dir() : "cdr"
    cab <expr> Rename "Rename ".expand('%:p:h')."/"
    cab <expr> Mkdir "Mkdir ".expand('%:p:h')."/"
    cab <expr> Rmdir "Rmdir ".expand('%:p:h')."/"
    iab ;e 1607772321@qq.com
    iab ;n chenxuan
]])
