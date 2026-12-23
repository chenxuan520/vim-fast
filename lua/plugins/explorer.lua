return {
    {
        "nvim-tree/nvim-tree.lua",
        cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeOpen", "NvimTreeFindFile" },
        keys = {
            { "<leader>n", "<cmd>NvimTreeToggle<CR>", silent = true, desc = "Toggle NvimTree" },
            { "<leader>N", "<cmd>NvimTreeFocus<CR>", silent = true, desc = "Focus NvimTree" },
        },
        config = function()
            require("nvim-tree").setup({
                view = {
                    width = math.floor(vim.o.columns * 0.15),
                },
                git = {
                    ignore = false,
                },
                update_focused_file = {
                    enable = true,
                    update_root = false,
                    ignore_list = {},
                },
                actions = {
                    open_file = {
                        resize_window = false,
                    },
                },
            })

            local api = require("nvim-tree.api")
            local group = vim.api.nvim_create_augroup("NvimTree", { clear = true })
            vim.api.nvim_create_autocmd("BufEnter", {
                group = group,
                pattern = "*",
                callback = function()
                    if vim.fn.winnr("$") == 1 and vim.bo.filetype == "NvimTree" then
                        vim.cmd("bnext")
                    elseif vim.bo.filetype ~= "NvimTree" and api.tree.is_visible() then
                        api.tree.find_file()
                    end
                end,
            })
        end,
    },

    {
        "stevearc/oil.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = {
            keymaps = {
                ["<s-enter>"] = { "actions.parent", mode = "n" },
                ["<CR>"] = "actions.select",
            },
        },
    },
}
