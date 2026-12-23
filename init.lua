-- vim-fast Neovim 入口（纯 Lua）

local is_reload = vim.g._vimfast_loaded == true
if is_reload then
    -- 重载时仅刷新无状态核心模块，保留运行态缓存（如 core.utils / lazy.nvim）
    for _, mod in ipairs({
        "core.options",
        "core.compat",
        "core.autocmds",
        "core.commands",
        "core.keymaps",
    }) do
        package.loaded[mod] = nil
    end
end

-- 1. 基础选项（mapleader 必须在 lazy.nvim 前设置）
require("core.options")

-- 2. 供共享 ftplugin/*.vim 调用的极薄兼容层
require("core.compat")

-- 3. 右键菜单系统
if is_reload then
    require("core.menu").reset()
else
    require("core.menu").setup()
end

-- 4. 核心 autocmd、命令与快捷键
require("core.autocmds")
require("core.commands")
require("core.keymaps")

-- 5. 插件管理（仅首次启动初始化 lazy.nvim）
if not is_reload then
    require("config.lazy")
    vim.g._vimfast_loaded = true
end
