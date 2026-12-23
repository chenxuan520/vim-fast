return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "master",
        build = ":TSUpdate",
        event = { "BufReadPost", "BufNewFile" },
        config = function()
            require("nvim-treesitter.configs").setup({
                -- 不在首次启动时强制从 GitHub 下载 parser，保证中国大陆零代理开箱可用；
                -- 需要额外语言 parser 时可手动执行 :TSInstall <lang>
                ensure_installed = {},
                auto_install = false,
                highlight = {
                    enable = true,
                    additional_vim_regex_highlighting = false,
                },
                indent = {
                    enable = true,
                },
            })
        end,
    },

    {
        "solarnz/thrift.vim",
        ft = "thrift",
    },
}
