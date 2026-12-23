return {
    {
        "exafunction/codeium.vim",
        cmd = { "Codeium" },
        init = function()
            vim.cmd("cab Codeium Codeium Enable")
        end,
    },

    {
        "chenxuan520/vim-ai-doubao",
        cmd = { "AIChat", "AI", "AIEdit", "AIConfigEdit" },
        keys = {
            { "<space>i", ":AIChat ", mode = { "n", "x" }, desc = "AI Chat" },
            { "<space>I", ":AIEdit ", mode = "x", desc = "AI Edit" },
            { "<leader>I", ":AIChat /tran <CR>", mode = "x", desc = "AI Translate" },
        },
        init = function()
            vim.g.vim_ai_name = "doubao"
            vim.cmd([[
                cab aic AIChat
                cab aie AIEdit
                cab ai  AI
            ]])

            require("core.menu").add_extra(function()
                vim.cmd("vnoremenu PopUp.Tran\\ Text :AIChat /tran <CR>")
            end)
        end,
    },
}
