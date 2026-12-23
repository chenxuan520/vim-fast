local function toggle_diffview()
    local lib = require("diffview.lib")
    if next(lib.views) ~= nil then
        vim.cmd("DiffviewClose")
    else
        vim.cmd("DiffviewOpen")
    end
end

-- 实时读取 gitsigns 内存中的 hunk 列表折叠未改动行，避免静态快照过期或启用第二套 Git 链路
function _G._vimfast_gitsigns_foldexpr()
    local hunks = require("gitsigns").get_hunks(vim.api.nvim_get_current_buf())
    if not hunks or #hunks == 0 then
        return 0
    end
    local lnum = vim.v.lnum
    for _, hunk in ipairs(hunks) do
        local start_l = math.max(1, hunk.added.start)
        local end_l = hunk.added.count == 0 and start_l or (hunk.added.start + hunk.added.count - 1)
        if lnum >= start_l and lnum <= end_l then
            return 0
        end
    end
    return 1
end

local fold_refresh_registered = false

local function ensure_fold_refresh_autocmd()
    if fold_refresh_registered then
        return
    end
    fold_refresh_registered = true
    local group = vim.api.nvim_create_augroup("VimFastGitsignsFold", { clear = true })
    vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "GitSignsUpdate",
        callback = function()
            for _, win in ipairs(vim.api.nvim_list_wins()) do
                if vim.wo[win].foldexpr == "v:lua._vimfast_gitsigns_foldexpr()" then
                    vim.api.nvim_win_call(win, function()
                        vim.wo.foldexpr = "v:lua._vimfast_gitsigns_foldexpr()"
                    end)
                end
            end
        end,
    })
end

local function fold_git_hunks(bufnr)
    local hunks = require("gitsigns").get_hunks(bufnr)
    if not hunks or #hunks == 0 then
        print("no git changes to fold")
        return
    end
    ensure_fold_refresh_autocmd()
    vim.wo.foldmethod = "expr"
    vim.wo.foldenable = true
    vim.wo.foldexpr = "v:lua._vimfast_gitsigns_foldexpr()"
end

return {
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            attach_to_untracked = false,
            signs = {
                add = { text = "+" },
                change = { text = "~" },
                delete = { text = "-" },
                topdelete = { text = "‾" },
                changedelete = { text = "~" },
            },
            on_attach = function(bufnr)
                local gs = require("gitsigns")
                local map = function(mode, lhs, rhs, desc)
                    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
                end

                map("n", "]g", function()
                    if vim.wo.diff then
                        vim.cmd.normal({ "]c", bang = true })
                    else
                        gs.nav_hunk("next")
                    end
                end, "Next git hunk")
                map("n", "[g", function()
                    if vim.wo.diff then
                        vim.cmd.normal({ "[c", bang = true })
                    else
                        gs.nav_hunk("prev")
                    end
                end, "Prev git hunk")
                map("n", "-g", gs.reset_hunk, "Reset git hunk")
                map("n", "<C-g>", gs.preview_hunk, "Preview git hunk")
                map("n", "zg", function()
                    fold_git_hunks(bufnr)
                end, "Fold unchanged git lines")
                map("n", "gB", function()
                    gs.blame_line({ full = true })
                end, "Git blame line popup")
                map("n", "=g", function()
                    gs.toggle_signs(true)
                end, "Enable git signs")
                map("n", "\\g", function()
                    gs.toggle_signs(false)
                end, "Disable git signs")
            end,
        },
    },

    {
        "sindrets/diffview.nvim",
        cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggle" },
        keys = {
            { "<space>d", toggle_diffview, silent = true, desc = "Toggle Diffview" },
            { "<leader>g", "<cmd>DiffviewFileHistory<CR>", desc = "Git commit history" },
            { "<leader>G", "<cmd>DiffviewFileHistory %<CR>", desc = "Git file history" },
            { "<leader><leader>g", "<cmd>DiffviewOpen<CR>", desc = "Git diff view" },
        },
        opts = {
            view = {
                merge_tool = {
                    layout = "diff3_mixed",
                    disable_diagnostics = true,
                },
            },
        },
        config = function(_, opts)
            require("diffview").setup(opts)
            vim.api.nvim_create_user_command("DiffviewToggle", toggle_diffview, { nargs = 0 })
        end,
    },

    {
        "tpope/vim-fugitive",
        cmd = { "Git", "G" },
        keys = {
            { "gb", "<cmd>Git blame<CR>", silent = true, nowait = true, desc = "Git blame (file)" },
        },
    },
}
