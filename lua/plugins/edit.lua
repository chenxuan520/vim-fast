return {
    {
        "kylechui/nvim-surround",
        event = "VeryLazy",
        opts = {},
    },

    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = {
            check_ts = true,
        },
    },

    {
        "folke/flash.nvim",
        event = "VeryLazy",
        opts = {
            modes = {
                char = {
                    enabled = true,
                    -- flash.nvim 约定为 [原动作] = 新触发键，用 { 替代 , 作为反向重复跳转
                    keys = { "f", "F", "t", "T", ";", [","] = "{" },
                },
            },
        },
        keys = {
            {
                "s",
                mode = "n",
                function()
                    require("flash").jump()
                end,
                desc = "Flash jump",
            },
            {
                "<leader>f",
                mode = { "n", "x", "o" },
                function()
                    require("flash").jump()
                end,
                desc = "Flash jump",
            },
            {
                "<leader>w",
                mode = { "n", "x", "o" },
                function()
                    require("flash").jump({
                        search = { mode = "search", max_length = 0 },
                        label = { after = { 0, 0 } },
                        pattern = "\\<\\k",
                    })
                end,
                desc = "Flash bidirectional word jump",
            },
            {
                "<C-s>",
                "<C-o>s",
                mode = "i",
                remap = true,
                silent = true,
                desc = "Flash jump from insert",
            },
        },
    },

    {
        "godlygeek/tabular",
        cmd = { "Tabularize" },
        keys = {
            { "<leader>T", ":Tabularize /", mode = { "n", "x" }, desc = "Tabularize" },
        },
    },

    {
        "chenxuan520/vim-snippets",
        init = function()
            vim.g.snips_author = "chenxuan"
            vim.g.snips_email = "1607772321@qq.com"
        end,
    },

    {
        "skywind3000/asyncrun.vim",
        init = function()
            vim.g.asyncrun_open = 6
            vim.g.asyncrun_bell = 0
        end,
        config = function()
            vim.keymap.set("n", "<space>:", ":AsyncRun ", { remap = true, desc = "AsyncRun" })
            vim.keymap.set("n", "<leader>A", ":AsyncRun ack -i ", { desc = "AsyncRun ack" })
        end,
    },
}
