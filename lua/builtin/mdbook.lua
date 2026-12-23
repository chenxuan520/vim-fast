local M = {}

local function travel(entries, indent, prefix, out, do_sort)
    if do_sort then
        entries = vim.fn.sort(entries, "N")
    end
    for _, name in ipairs(entries) do
        local full = prefix .. name
        if vim.fn.isdirectory(full) == 1 then
            local link = full .. "/README.md"
            if vim.fn.filereadable(link) == 0 then
                link = ""
            end
            if vim.fn.filereadable(full .. ".md") == 1 then
                link = full .. ".md"
            end
            table.insert(out, string.format("%s- [%s](%s)", indent, name, link))
            travel(vim.fn.readdir(full), indent .. "\t", full .. "/", out, do_sort)
        else
            if not full:find("README.md", 1, true) and not full:find("SUMMARY.md", 1, true) then
                local ext = vim.fn.fnamemodify(full, ":e")
                local stem_path = vim.fn.fnamemodify(full, ":r")
                if vim.fn.isdirectory(stem_path) == 0 then
                    if ext ~= "md" then
                        print("Warning: " .. full .. "  is not md file,ignore")
                    else
                        local title = vim.fn.fnamemodify(full, ":t:r")
                        table.insert(out, string.format("%s- [%s](%s)", indent, title, full))
                    end
                end
            end
        end
    end
end

function M.mkbook_file(dir)
    local head = vim.g.mdbook_head or "#Summary\n\n"
    local do_sort = (vim.g.mdbook_sort == nil) or (vim.g.mdbook_sort ~= 0)
    if vim.fn.isdirectory(dir) == 0 then
        vim.notify("please back to root dir", vim.log.levels.WARN)
        return ""
    end

    local prev_cwd = vim.fn.getcwd()
    local lines = {}
    local ok, err = pcall(function()
        vim.cmd("cd " .. vim.fn.fnameescape(dir))
        if vim.fn.filereadable("./README.md") == 1 then
            table.insert(lines, "- [README](./README.md)")
        end
        travel(vim.fn.readdir("."), "", "./", lines, do_sort)
    end)
    vim.cmd("cd " .. vim.fn.fnameescape(prev_cwd))
    if not ok then
        error(err)
    end
    if #lines == 0 then
        return head
    end
    return head .. table.concat(lines, "\n") .. "\n"
end

return M
