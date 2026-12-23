local M = {}

vim.g.term_exit_code = 0

local function find_config_way()
    return vim.fn.findfile(".config.vim", vim.fn.getcwd() .. ";")
end

local function find_root()
    local gitdir = vim.fn.finddir(".git", vim.fn.getcwd() .. ";")
    if gitdir ~= "" then
        if gitdir == ".git" then
            return vim.fn.getcwd()
        end
        return vim.fn.fnamemodify(gitdir, ":h")
    end
    return ""
end

local function find_task(task_list, name)
    for _, task in ipairs(task_list) do
        if task.name == name then
            return task
        end
    end
    return nil
end

local run_task

local function run_workflow(task_list, dict)
    if not dict.begin or not dict.next then
        print("define no ok")
        return
    end
    local begin_task = find_task(task_list, dict.begin)
    if not begin_task or not find_task(task_list, dict.next) then
        vim.api.nvim_err_writeln("no such task")
        return
    end
    local clear_end = (begin_task.quickfix or 0) == 0 and (begin_task.mode or "") ~= "quickfix"
    run_task(dict.begin, { next = dict.next, clear_end = clear_end })
end

run_task = function(name, overrides)
    local task_list = vim.g.Term_project_task or {}
    local options = {}
    local found = false

    for _, raw_task in ipairs(task_list) do
        if name == "" or raw_task.name == name then
            local task = vim.deepcopy(raw_task)
            if overrides then
                if overrides.clear_end then
                    task.end_script = ""
                end
                if overrides.next then
                    task.next = overrides.next
                end
            end
            found = true

            if task.mode then
                if task.mode == "quickfix" then
                    task.quickfix = 1
                elseif task.mode == "term" then
                    task.quickfix = 0
                elseif task.mode == "workflow" then
                    run_workflow(task_list, task)
                    return
                elseif task.mode == "shell" then
                    if not task.command then
                        print((task.name or "") .. " command is null")
                        return
                    end
                    print(vim.fn.system(task.command))
                    vim.g.term_exit_code = 0
                    return
                else
                    print("unknown task mode")
                    return
                end
            end

            if not task.command then
                print((task.name or "") .. " command is null")
                return
            end

            options.cwd = task.path or vim.fn.expand("%:p:h")

            if task.pre_script and task.pre_script ~= "" then
                vim.cmd(task.pre_script)
            end

            vim.g.asyncrun_exit = task.end_script or ""

            if task.close and task.close ~= 0 then
                if task.close == 1 then
                    vim.g.asyncrun_exit = "cclose|" .. vim.g.asyncrun_exit
                elseif task.close == 2 then
                    vim.g.asyncrun_exit = "if g:asyncrun_code==0|cclose|endif|" .. vim.g.asyncrun_exit
                elseif task.close == 3 then
                    local height = vim.g.asyncrun_open or 6
                    vim.g.asyncrun_open = 0
                    vim.g.asyncrun_exit = "let g:asyncrun_open = " .. height .. "|copen|" .. vim.g.asyncrun_exit
                end
            end

            local next_task = (task.next and task.next ~= "") and task.next or nil
            if next_task then
                local next_call = string.format("call v:lua.require('builtin.termtask').task_run(%q)", next_task)
                vim.g.asyncrun_exit = "if g:asyncrun_code==0|cclose|" .. next_call .. "|endif|"
            end

            if task.quickfix and task.quickfix ~= 0 then
                if task.type == "tab" then
                    options.pos = "tab"
                elseif task.type == "vsplit" then
                    options.pos = "left"
                end
                vim.fn["asyncrun#run"]("", options, task.command)
                return
            end

            if task.close == 2 then
                task.command = 'bash -c "' .. task.command .. ' || bash"'
            end

            if task.command:find(";", 1, true) and (task.close or 2) ~= 2 then
                task.command = 'bash -c "' .. task.command .. '"'
            end

            local end_script = (task.end_script and task.end_script ~= "") and task.end_script or nil
            if next_task or end_script then
                options.on_exit = function(_, exit_code)
                    vim.g.term_exit_code = exit_code
                    print(exit_code)
                    if next_task and exit_code == 0 then
                        M.task_run(next_task)
                    end
                    if end_script then
                        vim.cmd(end_script)
                    end
                end
            end

            if task.close == 1 or task.close == 2 then
                vim.g.nvim_term_open = nil
            else
                vim.g.nvim_term_open = 1
            end

            if task.type == "tab" then
                vim.cmd("tabedit")
                vim.fn.termopen(task.command, options)
            elseif task.type == "vsplit" then
                vim.cmd("vsplit")
                vim.cmd("enew")
                vim.fn.termopen(task.command, options)
            else
                vim.cmd("split")
                vim.cmd("enew")
                vim.fn.termopen(task.command, options)
            end

            break
        end
    end

    if not found then
        print("no this task name")
    end
end

function M.task_run(name)
    local cfg = find_config_way()
    if cfg ~= "" and vim.fn.filereadable(cfg) == 1 then
        vim.cmd("source " .. vim.fn.fnameescape(cfg))
        print("load success")
    else
        vim.notify("no config file", vim.log.levels.WARN)
        return
    end

    local tasks = vim.g.Term_project_task or {}
    for _, task in ipairs(tasks) do
        if not task.name or task.name == "" then
            vim.api.nvim_err_writeln("task need name")
            return
        end
        if task.key and task.key ~= "" then
            local tname = task.name
            vim.keymap.set("n", task.key, function()
                run_task(tname)
            end)
        end
    end

    if name and name ~= "" then
        run_task(name)
    end
end

function M.config_edit()
    local cfg = find_config_way()
    if cfg ~= "" then
        vim.cmd("edit " .. vim.fn.fnameescape(cfg))
        return
    end
    local root = find_root()
    if root ~= "" then
        vim.cmd("edit " .. vim.fn.fnameescape(root .. "/.config.vim"))
    else
        vim.cmd("edit .config.vim")
        vim.cmd("redraw")
        vim.notify("cannot find .git dir, create config in pwd", vim.log.levels.WARN)
    end
end

function M.get_dir()
    local root = find_root()
    return root ~= "" and root or vim.fn.getcwd()
end

function M.task_list(arglead)
    local cfg = find_config_way()
    if cfg ~= "" and vim.fn.filereadable(cfg) == 1 then
        vim.cmd("source " .. vim.fn.fnameescape(cfg))
    else
        vim.notify("no config file", vim.log.levels.WARN)
        return {}
    end

    local result = {}
    for _, task in ipairs(vim.g.Term_project_task or {}) do
        if task.name then
            if not arglead or arglead == "" or vim.startswith(task.name, arglead) then
                table.insert(result, task.name)
            end
        end
    end
    return result
end

local function get_target_text(mode)
    if mode == "v" then
        return require("core.utils").yank_visual_selection()
    end
    return vim.fn.expand("<cword>")
end

function M.cmd_exec(mode)
    local text = get_target_text(mode)
    local cmd = vim.g.term_cmd or ""
    if cmd == "" then
        print("cmd no define")
        return
    end
    print(vim.fn.system(cmd .. ' "' .. text .. '"'))
end

return M
