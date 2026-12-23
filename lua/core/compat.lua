-- 向共享 ftplugin 提供 SetTypeIndex 和 SaveAsRoot，保留原 Vimscript 全局函数名。

local M = {}

function M.set_type_index(index_type, index_num)
    if index_type == "tab" then
        vim.bo.expandtab = false
    else
        vim.bo.expandtab = true
    end
    local n = tonumber(index_num)
    vim.bo.shiftwidth = n
    vim.bo.softtabstop = n
end

function M.save_as_root()
    vim.cmd("silent! w !pkexec env DISPLAY=$DISPLAY XAUTHORITY=$XAUTHORITY tee % >/dev/null")
    vim.cmd("edit! " .. vim.fn.fnameescape(vim.fn.expand("%")))
end

vim.cmd([[
function! g:SetTypeIndex(index_type, index_num) abort
    call v:lua.require('core.compat').set_type_index(a:index_type, a:index_num)
endfunction

function! SaveAsRoot() abort
    call v:lua.require('core.compat').save_as_root()
endfunction
]])

return M
