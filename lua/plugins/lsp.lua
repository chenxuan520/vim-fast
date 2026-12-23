local function check_backspace()
    local col = vim.fn.col(".") - 1
    return col == 0 or vim.fn.getline("."):sub(col, col):match("%s") ~= nil
end

local function show_documentation()
    if vim.fn.CocAction("hasProvider", "hover") then
        vim.fn.CocActionAsync("doHover")
    else
        vim.fn.feedkeys("K", "in")
    end
end

local function termcode(key)
    return vim.api.nvim_replace_termcodes(key, true, false, true)
end

return {
    {
        "neoclide/coc.nvim",
        branch = "release",
        init = function()
            vim.g.coc_disable_startup_warning = 1
        end,
        config = function()
            local map = vim.keymap.set
            local menu = require("core.menu")

            -- Coc 返回已编码按键序列，禁止再次转换，避免破坏补全菜单行为
            local pum_opts = { silent = true, expr = true, replace_keycodes = false }
            map("i", "<TAB>", function()
                if vim.fn["coc#pum#visible"]() == 1 then
                    return vim.fn["coc#pum#next"](1)
                elseif check_backspace() then
                    return termcode("<TAB>")
                else
                    return vim.fn["coc#refresh"]()
                end
            end, pum_opts)
            map("i", "<S-TAB>", function()
                if vim.fn["coc#pum#visible"]() == 1 then
                    return vim.fn["coc#pum#next"](1)
                elseif check_backspace() then
                    return termcode("<TAB>")
                else
                    return vim.fn["coc#refresh"]()
                end
            end, pum_opts)
            map("i", "<Right>", function()
                if vim.fn["coc#pum#visible"]() == 1 then
                    return vim.fn["coc#pum#confirm"]()
                end
                return termcode("<Right>")
            end, pum_opts)
            map("i", "<C-p>", function()
                if vim.fn["coc#pum#visible"]() == 1 then
                    return vim.fn["coc#pum#prev"](1)
                end
                return termcode("<C-[>")
            end, pum_opts)

            -- 代码导航（gr 加 nowait 避免与 Neovim 0.11 默认 gr* 映射冲突产生 1s 等待）
            map("n", "<leader>u", "<Plug>(coc-definition)", { remap = true })
            map("n", "<leader>U", "<Plug>(coc-type-definition)", { remap = true })
            map("n", "gd", "<Plug>(coc-definition)", { silent = true, remap = true })
            map("n", "gD", "<Plug>(coc-type-definition)", { silent = true, remap = true })
            map("n", "gr", "<Plug>(coc-references)", { silent = true, nowait = true, remap = true })
            map("n", "gi", "<Plug>(coc-implementation)", { silent = true, remap = true })

            -- 重构与重命名
            map("n", "<space>r", "<Plug>(coc-refactor)", { remap = true })
            map("n", "<leader>r", "<Plug>(coc-rename)", { remap = true })

            -- 诊断跳转与列表
            map("n", "<F3>", "<Plug>(coc-diagnostic-prev)", { silent = true, remap = true })
            map("n", "<F4>", "<Plug>(coc-diagnostic-next)", { silent = true, remap = true })
            map("n", "[w", "<Plug>(coc-diagnostic-prev)", { silent = true, remap = true })
            map("n", "]w", "<Plug>(coc-diagnostic-next)", { silent = true, remap = true })
            map("n", "-w", "<Plug>(coc-fix-current)", { silent = true, remap = true })
            map("n", "=w", ":<C-u>CocList --normal diagnostics<CR>", { silent = true, nowait = true })
            map("n", "<space>w", ":<C-u>CocList --normal diagnostics<CR>", { silent = true, nowait = true })

            -- 函数与类文本对象
            map({ "x", "o" }, "if", "<Plug>(coc-funcobj-i)", { remap = true })
            map({ "x", "o" }, "af", "<Plug>(coc-funcobj-a)", { remap = true })
            map({ "x", "o" }, "ic", "<Plug>(coc-classobj-i)", { remap = true })
            map({ "x", "o" }, "ac", "<Plug>(coc-classobj-a)", { remap = true })

            -- CodeAction 与范围选择
            map("n", "<leader>a", "<Plug>(coc-codeaction)", { remap = true })
            map("x", "<leader>a", "<Plug>(coc-codeaction-selected)", { remap = true })
            map("n", "<leader>l", "<Plug>(coc-codelens-action)", { remap = true })
            map({ "n", "x" }, "<leader>s", "<Plug>(coc-range-select)", { silent = true, remap = true })

            -- 格式化与整理 import
            vim.api.nvim_create_user_command("Format", function()
                vim.fn.CocActionAsync("format")
            end, { nargs = 0 })
            vim.api.nvim_create_user_command("Import", function()
                vim.fn.CocActionAsync("runCommand", "editor.action.organizeImport")
            end, { nargs = 0 })
            map("n", "<leader><leader>f", ":Format<CR>", { remap = true })

            -- Coc 列表与当前函数名
            map("n", "<space><space>c", ":CocConfig<CR>", { silent = true, nowait = true, remap = true })
            map("n", "<space><space>l", ":CocList --normal extensions<CR>", { silent = true, nowait = true, remap = true })
            map("n", "<space><space>j", ":CocList outline<CR>", { silent = true, nowait = true, remap = true })
            map("n", "<space><space>k", function()
                print(vim.fn.CocAction("getCurrentFunctionSymbol"))
            end, { silent = true, nowait = true })

            -- 悬浮文档与鼠标跳转
            map("n", "<Plug>(vimfast-coc-hover)", show_documentation, { silent = true })
            map("n", "K", show_documentation, { silent = true })
            map("n", "gh", show_documentation, { silent = true })

            map("n", "<C-LeftMouse>", "<LeftMouse><Plug>(coc-definition)", { remap = true })
            map("n", "<A-LeftMouse>", "<LeftMouse><Plug>(coc-definition)", { remap = true })
            map("n", "<C-RightMouse>", "<LeftMouse><Plug>(vimfast-coc-hover)", { remap = true })
            map("n", "<A-RightMouse>", "<LeftMouse><Plug>(vimfast-coc-hover)", { remap = true })

            -- 右键菜单挂载 Coc 跳转项
            menu.add_extra(function()
                if vim.bo.buftype == "" then
                    vim.cmd([[
                        nmenu <silent> PopUp.Coc\ Define gd
                        nmenu <silent> PopUp.Coc\ Refer  gr
                    ]])
                end
            end)
        end,
    },

    {
        "preservim/tagbar",
        cmd = { "Tagbar", "TagbarToggle" },
        init = function()
            vim.g.tagbar_width = 22
        end,
    },

    {
        "liuchengxu/vista.vim",
        cmd = { "Vista" },
        keys = {
            { "<leader>t", "<cmd>Vista!!<CR>", silent = true, desc = "Toggle Vista" },
        },
        init = function()
            vim.g.vista_default_executive = "ctags"
            vim.g["vista#renderer#enable_icon"] = 0
            vim.g.vista_sidebar_width = 22
            vim.g.vista_echo_cursor = 0
            vim.g.vista_stay_on_open = 0
        end,
        config = function()
            local group = vim.api.nvim_create_augroup("Vista", { clear = true })
            vim.api.nvim_create_autocmd("BufEnter", {
                group = group,
                pattern = "*",
                callback = function()
                    if (vim.bo.filetype == "vista" or vim.bo.filetype == "vista_markdown") and vim.fn.winnr("$") == 1 then
                        local keys = vim.api.nvim_replace_termcodes(":vsplit|bn<CR>", true, false, true)
                        vim.api.nvim_feedkeys(keys, "n", false)
                    end
                end,
            })
        end,
    },
}
