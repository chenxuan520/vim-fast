return {
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = {
            options = {
                theme = "auto",
            },
            sections = {
                lualine_c = {
                    {
                        "filename",
                        path = 1,
                        file_status = true,
                        newfile_status = true,
                    },
                    { "g:coc_status" },
                },
                lualine_x = {
                    "encoding",
                    "fileformat",
                    "filetype",
                    function()
                        return vim.api.nvim_buf_line_count(0)
                    end,
                },
            },
        },
    },

    {
        "akinsho/bufferline.nvim",
        config = function()
            local hl_bold = {
                fg = "#15161e",
                bg = "#9ece6a",
                bold = true,
                italic = true,
            }
            local hl_change = {
                fg = "#ff9e64",
                bg = "#9ece6a",
            }
            local hl_normal = {
                fg = "#000000",
                bg = "#9ece6a",
            }
            local hl_sep = {
                bg = "#9ece6a",
            }

            require("bufferline").setup({
                options = {
                    diagnostics = "coc",
                    separator_style = "slope",
                    indicator = {
                        style = "underline",
                    },
                },
                highlights = {
                    buffer_selected = hl_bold,
                    tab_selected = hl_bold,
                    separator_selected = hl_sep,
                    tab_separator_selected = hl_sep,
                    indicator_selected = hl_sep,
                    close_button_selected = hl_normal,
                    numbers_selected = hl_sep,
                    diagnostic_selected = hl_bold,
                    pick_selected = hl_bold,
                    modified_selected = hl_change,
                    duplicate_selected = hl_sep,
                    hint_selected = hl_bold,
                    info_selected = { fg = "#1abc9c", bg = "#9ece6a" },
                    warning_selected = { fg = "#ff9e64", bg = "#9ece6a" },
                    error_selected = { fg = "#db4b4b", bg = "#9ece6a" },
                },
            })
        end,
    },

    {
        "chenxuan520/my-vim-dashboard",
        init = function()
            vim.g.dashboard_disable_statusline = 1
        end,
        config = function()
            vim.keymap.set("n", "<space>S", ":SessionSave<CR>", { desc = "Save session" })
            vim.keymap.set("n", "<space>s", ":SessionLoad<CR>", { desc = "Load session" })
        end,
    },

    {
        "petertriho/nvim-scrollbar",
        opts = {},
    },
}
