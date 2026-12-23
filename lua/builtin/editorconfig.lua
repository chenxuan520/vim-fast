local M = {}

local sections = {}
local path_prefix = ""

local function find_config()
    return vim.fn.findfile(".editorconfig", vim.fn.getcwd() .. ";")
end

local function set_option(key, val)
    local lower_key = key:lower()
    if lower_key == "indent_style" then
        local lower_val = val:lower()
        if lower_val == "tab" then
            vim.bo.expandtab = false
        elseif lower_val == "space" then
            vim.bo.expandtab = true
        else
            print("unknown " .. val)
        end
    elseif lower_key == "tab_width" then
        local n = tonumber(val)
        if n then
            vim.bo.tabstop = n
        end
    elseif lower_key == "indent_size" then
        local n = tonumber(val)
        if n then
            vim.bo.shiftwidth = n
            vim.bo.softtabstop = n
        end
    elseif lower_key == "charset" then
        vim.bo.fileencoding = val
    end
end

local function analyse_file(file)
    if file == "" or vim.fn.filereadable(file) == 0 then
        vim.notify("cannot find .editorconfig file", vim.log.levels.WARN)
        return
    end
    path_prefix = vim.fn.fnamemodify(file, ":p:h")
    sections = {}
    local section = ""
    local section_opts = {}

    for _, line in ipairs(vim.fn.readfile(file)) do
        if line == "" or line:match("^%s*#") or line:match("^%s*;") then
        elseif line:match("^%s*%[") then
            local sec = line:match("^%s*%[(.+)%]%s*$")
            if sec and sec ~= "" then
                if section ~= "" and next(section_opts) ~= nil then
                    table.insert(sections, { pattern = section, opts = section_opts })
                end
                section = sec
                section_opts = {}
            end
        else
            local k, v = line:match("^%s*([%w_%-]+)%s*=%s*([%w_%-]+)")
            if k and v then
                section_opts[k] = v
            else
                print(line .. " unknown config")
            end
        end
    end

    if section ~= "" and next(section_opts) ~= nil then
        table.insert(sections, { pattern = section, opts = section_opts })
    end
end

local function clear_state()
    pcall(vim.api.nvim_clear_autocmds, { group = "EditorConfig" })
    sections = {}
    path_prefix = ""
end

function M.run()
    if path_prefix == "" then
        return
    end
    local dir = vim.fn.expand("%:p:h")
    if not dir:find(path_prefix, 1, true) then
        return
    end
    local name = vim.fn.expand("%")
    local tail = vim.fn.expand("%:t")
    for _, entry in ipairs(sections) do
        local regpat = vim.fn.glob2regpat(entry.pattern)
        local target = entry.pattern:find("/", 1, true) and name or tail
        local matched = vim.fn.match(target, regpat) ~= -1
            or (target ~= name and vim.fn.match(name, regpat) ~= -1)
        if matched then
            for k, v in pairs(entry.opts) do
                set_option(k, v)
            end
        end
    end
end

function M.enable()
    analyse_file(find_config())
    if #sections > 0 then
        local group = vim.api.nvim_create_augroup("EditorConfig", { clear = true })
        vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
            group = group,
            callback = M.run,
        })
        M.run()
        print("load success")
    else
        clear_state()
    end
end

function M.disable()
    clear_state()
    print("clear success")
end

function M.edit_config_file()
    local name = find_config()
    local is_new = false
    if name == "" then
        is_new = true
        name = require("builtin.termtask").get_dir() .. "/.editorconfig"
    end
    vim.cmd("edit " .. vim.fn.fnameescape(name))
    if is_new then
        local lines = {
            "# this is a example for editorconfig",
            "",
            "root = true",
            "",
            "[*]",
            "indent_style = tab",
            "tab_width = 4",
        }
        vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    end
end

return M
