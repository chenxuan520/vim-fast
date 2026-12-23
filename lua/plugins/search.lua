return {
    {
        "Yggdroot/LeaderF",
        build = "./install.sh",
        init = function()
            vim.g.Lf_HideHelp = 1
            vim.g.Lf_WindowPosition = "popup"
            vim.g.Lf_StlSeparator = { left = "", right = "" }
            vim.g.Lf_PreviewInPopup = 1
            vim.g.Lf_PreviewResult = {
                Function = 1,
                Rg = 1,
                Line = 1,
                BufTag = 1,
                Jumps = 1,
            }
            vim.g.Lf_CommandMap = {
                ["<C-J>"] = { "<C-J>", "<C-N>" },
                ["<C-K>"] = { "<C-P>", "<C-K>" },
                ["<C-P>"] = { "<C-L>" },
                ["<HOME>"] = { "<C-A>" },
                ["<Del>"] = { "<Del>", "<C-D>" },
            }
            vim.g.Lf_UseCache = 0
            vim.g.Lf_WildIgnore = {
                dir = { ".svn", ".git", ".hg", ".vscode", ".idea", "bin", "static" },
                file = { "*.sw?", "~$*", "*.bak", "*.exe", "*.o", "*.so", "*.py[co]", "*.out" },
            }
        end,
        config = function()
            local map = vim.keymap.set
            local utils = require("core.utils")

            map("n", "<space>f", ":LeaderfFile<CR>", { desc = "LeaderF files" })
            map("n", "<space>F", ":LeaderfMru<CR>", { desc = "LeaderF MRU" })
            map("n", "<leader>b", ":LeaderfBuffer<CR>", { desc = "LeaderF buffers" })
            map("n", "<space>b", ":LeaderfBuffer<CR>", { desc = "LeaderF buffers" })

            map("n", "<space>t", ":LeaderfFunction<CR>", { desc = "LeaderF functions" })
            map("n", "<space>T", ":LeaderfFunctionAll<CR>", { desc = "LeaderF all functions" })
            map("x", "<space>t", function()
                vim.cmd("Leaderf function --all --input " .. utils.get_select_area())
            end, { desc = "LeaderF function from selection" })

            map("n", "<space>h", ":LeaderfHelp<CR>", { desc = "LeaderF help" })
            map("n", "<space>H", ":Leaderf help --input key:<CR>", { desc = "LeaderF key help" })
            map("x", "<space>h", function()
                vim.cmd("Leaderf help --input " .. utils.get_select_area())
            end, { desc = "LeaderF help from selection" })

            map("n", "<space>/", ":LeaderfLine<CR>", { desc = "LeaderF line" })
            map("x", "<space>/", function()
                vim.cmd("Leaderf line --input " .. utils.get_select_area())
            end, { desc = "LeaderF line from selection" })
            map("n", "<space>?", ":LeaderfLineAll<CR>", { desc = "LeaderF line all" })
            map("x", "<space>?", function()
                vim.cmd("Leaderf line --all --input " .. utils.get_select_area())
            end, { desc = "LeaderF line all from selection" })

            map("n", "<space>a", ":Leaderf rg -i<CR>", { desc = "LeaderF ripgrep" })
            map("n", "<space>A", function()
                vim.cmd("Leaderf rg -i --input '" .. vim.fn.getreg("+"):gsub("[\r\n]+$", "") .. "'")
            end, { desc = "LeaderF ripgrep clipboard" })
            map("x", "<space>a", function()
                vim.cmd("Leaderf rg -i --input " .. utils.get_select_area())
            end, { desc = "LeaderF ripgrep selection" })

            map("n", "<space>j", ":LeaderfBufTag<CR>", { desc = "LeaderF buffer tags" })
            map("n", "<space>J", ":LeaderfBufTagAll<CR>", { desc = "LeaderF all buffer tags" })
            map("n", "<space>k", ":Leaderf jumps<CR><Tab>", { desc = "LeaderF jumps" })
            map("n", "<space>l", ":Leaderf --recall<CR><Tab>", { desc = "LeaderF recall" })
            map("n", "<space>Q", ":Leaderf quickfix<CR><Tab>", { desc = "LeaderF quickfix" })
            map("n", "<F1>", ":LeaderfColorscheme<CR>", { desc = "LeaderF colorscheme" })

            map("n", "=l", function()
                vim.g.Lf_WorkingDirectoryMode = "ac"
            end, { silent = true, nowait = true, desc = "LeaderF cwd mode ac" })
            map("n", "\\l", function()
                vim.g.Lf_WorkingDirectoryMode = "c"
            end, { silent = true, nowait = true, desc = "LeaderF cwd mode c" })
        end,
    },
}
