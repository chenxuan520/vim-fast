-- 右键 PopUp 菜单管理，同时兼容 Lua 插件钩子与共享 ftplugin/*.vim 注册。

local M = {}

local lua_extra_menus = {}

function M.mouse_config()
    vim.opt.mouse = "a"
    vim.opt.mousemodel = "popup_setpos"

    vim.cmd([[
        vnoremenu PopUp.Yank\ Text "+y
        vnoremenu PopUp.Cut\ Text "+d
        vnoremenu PopUp.Del\ Text "_d
        vnoremenu PopUp.Paste\ Text "+p
        vnoremenu PopUp.-Sep- :<CR>

        nnoremenu PopUp.Paste\ Text "+p
        nnoremenu PopUp.Select\ All ggVG
        nnoremenu PopUp.Back\ Pos <C-o>zz
        nnoremenu PopUp.Next\ Pos <C-i>zz

        nnoremenu PopUp.Open\ Fold  zO
        nnoremenu PopUp.Close\ Fold zC

        nnoremenu PopUp.Close\ Mouse :set mouse=<CR>
        nnoremenu PopUp.-Sep- :<CR>

        tlnoremenu PopUp.Exit\ Term exit<CR>
    ]])
end

function M.reset()
    pcall(vim.cmd, "unmenu PopUp")
    M.mouse_config()
end

function M.add_extra(fn)
    if type(fn) ~= "function" then
        vim.api.nvim_err_writeln("menu extra hook must be a function")
        return
    end
    table.insert(lua_extra_menus, fn)
end

function M.refresh()
    -- 优先调用当前文件类型的菜单函数，未注册时使用默认菜单
    vim.cmd([[
        if exists('g:rightmouse_popupmenu') && has_key(g:rightmouse_popupmenu, &ft)
            call g:rightmouse_popupmenu[&ft]()
        else
            call MouseConfig()
        endif
        if exists('g:rightmouse_extramenu') && !empty(g:rightmouse_extramenu)
            for s:Func_name in g:rightmouse_extramenu
                call s:Func_name()
            endfor
        endif
    ]])

    for _, fn in ipairs(lua_extra_menus) do
        fn()
    end
end

function M.setup()
    -- 清理 Neovim 0.11+ 内置右键菜单回调，避免重建 PopUp 后报 E329
    if vim.fn.exists("#nvim.popupmenu#MenuPopup") == 1 then
        pcall(vim.api.nvim_clear_autocmds, { group = "nvim.popupmenu" })
    end

    -- 暴露共享 ftplugin/*.vim 依赖的全局菜单表与函数
    vim.cmd([[
        let g:rightmouse_popupmenu = get(g:, 'rightmouse_popupmenu', {})
        let g:rightmouse_extramenu = get(g:, 'rightmouse_extramenu', [])

        function! MouseConfig() abort
            call v:lua.require('core.menu').mouse_config()
        endfunction

        function! AddMouseMenu(func) abort
            if type(a:func) != 2
                echoerr 'func must be function'
                return
            endif
            call add(g:rightmouse_extramenu, a:func)
        endfunction

        function! RightMouseMenu() abort
            call v:lua.require('core.menu').refresh()
        endfunction
    ]])

    M.reset()
end

return M
