local M = {}

local function find_template_path(suffix)
    local candidates = {
        vim.fn.stdpath("config") .. "/ftplugin/template/template." .. suffix,
        (vim.env.HOME or "") .. "/.vim/ftplugin/template/template." .. suffix,
    }
    for _, path in ipairs(candidates) do
        if vim.fn.filereadable(path) == 1 then
            return path
        end
    end
    return nil
end

function M.read_template_file(suffix)
    local path = find_template_path(suffix)
    if not path then
        return
    end
    local content = vim.fn.readfile(path)
    if #content == 0 then
        return
    end
    vim.fn.append(0, content)
end

function M.create_code()
    local ext = vim.fn.expand("%:e")
    if ext ~= "" then
        M.read_template_file(ext)
    end
end

return M
