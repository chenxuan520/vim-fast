local M = {}

local state = {
    input = "",
    is_continue = true,
    last_change_files = {},
    last_change_idx = 0,
    direct_file = 0,
}

local function termcode(s)
    return vim.api.nvim_replace_termcodes(s, true, false, true)
end

local special_keys = {
    [termcode("<BS>")] = "<bs>",
    [termcode("<S-Tab>")] = "<s-tab>",
    [termcode("<LeftMouse>")] = "<leftmouse>",
    [termcode("<C-LeftMouse>")] = "<c-leftmouse>",
    [termcode("<RightMouse>")] = "<rightmouse>",
    [termcode("<C-RightMouse>")] = "<c-rightmouse>",
}
local del_key = termcode("<Del>")

local function normalize_lhs(s)
    local norm = s:gsub("\\\\", "\\"):gsub("<[^>]+>", string.lower)
    local leader = vim.g.mapleader
    if leader and leader ~= "" and vim.startswith(norm, leader) then
        norm = "<leader>" .. norm:sub(#leader + 1)
    end
    return norm
end

local function extract_keymap_lhs(line)
    return line:match('map%(%b{},%s*["\'](.-)["\']%s*,')
        or line:match('map%(["\'][^"\']*["\'],%s*["\'](.-)["\']%s*,')
        or line:match('keymap%.set%(%b{},%s*["\'](.-)["\']%s*,')
        or line:match('keymap%.set%(["\'][^"\']*["\'],%s*["\'](.-)["\']%s*,')
        or line:match('^%s*{%s*["\'](.-)["\']%s*,')
end

local function search_lua_keymap_sources(lhs, add_location)
    local lua_dir = vim.fn.stdpath("config") .. "/lua"
    if vim.fn.isdirectory(lua_dir) == 0 then
        return
    end
    local target = normalize_lhs(lhs)
    local files = vim.fn.globpath(lua_dir, "**/*.lua", false, true)
    for _, file in ipairs(files) do
        for lnum, line in ipairs(vim.fn.readfile(file)) do
            local captured = extract_keymap_lhs(line)
            if captured and normalize_lhs(captured) == target then
                add_location(file, lnum)
            end
        end
    end
end

function M.open_file(direct)
    if state.input == "" then
        print("first find key first")
        return
    end

    if #state.last_change_files == 0 then
        local out = vim.fn.execute("verbose map " .. state.input .. " | verbose map! " .. state.input, "silent")
        local seen = {}
        local function add_location(file, line)
            local key = file .. ":" .. tostring(line)
            if not seen[key] then
                seen[key] = true
                table.insert(state.last_change_files, { file = file, line = tonumber(line) or 1 })
            end
        end

        local pending_lua_loc = false
        local need_lua_search = false
        for _, line in ipairs(vim.split(out, "\n", { plain = true })) do
            local lua_file, lua_line = line:match("<Lua %d+: (.-):(%d+)>")
            if lua_file and lua_line then
                -- lazy.nvim 懒加载包装回调指向插件管理器内部，转为反查用户 spec 定义位置
                if lua_file:find("/lazy.nvim/", 1, true) then
                    need_lua_search = true
                else
                    add_location(lua_file, lua_line)
                end
                pending_lua_loc = true
            else
                local m = vim.fn.matchlist(line, "\\~\\?/\\S* \\(line\\|行\\) \\d*")
                if #m > 0 and m[1] ~= "" then
                    local parts = vim.split(m[1], "%s+", { trimempty = true })
                    if parts[1] and parts[3] then
                        add_location(parts[1], parts[3])
                    end
                    pending_lua_loc = false
                else
                    local last_file = line:match("Last set from (%S+)")
                    if last_file then
                        if not pending_lua_loc then
                            need_lua_search = true
                        end
                        pending_lua_loc = false
                    end
                end
            end
        end
        if need_lua_search then
            search_lua_keymap_sources(state.input, add_location)
        end
        state.last_change_idx = 0
    end

    if #state.last_change_files == 0 then
        print("nofind")
        return
    end

    if direct == 1 then
        state.last_change_idx = state.last_change_idx + 1
        if state.last_change_idx > #state.last_change_files then
            state.last_change_idx = 1
        end
    else
        state.last_change_idx = state.last_change_idx - 1
        if state.last_change_idx < 1 then
            state.last_change_idx = #state.last_change_files
        end
    end

    local target = state.last_change_files[state.last_change_idx]
    vim.cmd("edit " .. vim.fn.fnameescape(target.file))
    vim.fn.cursor(target.line, 0)
    vim.cmd("normal! zz")
    if state.direct_file == 1 then
        vim.cmd("redraw!")
    end
end

local function on_finish()
    local mode = vim.g.findkey_mode ~= nil and vim.g.findkey_mode or 1
    if mode ~= 0 then
        state.is_continue = false
    elseif state.is_continue then
        return
    end

    if state.direct_file == 1 then
        M.open_file(1)
        return
    end

    print("detect key: " .. state.input)
    if state.input ~= "" then
        vim.api.nvim_echo({ { "vis/nor/sel/oper model", "WarningMsg" } }, false, {})
        vim.cmd("verbose map " .. state.input)
        vim.api.nvim_echo({ { "insert/command model", "WarningMsg" } }, false, {})
        vim.cmd("verbose map! " .. state.input)
        print("")
    else
        vim.api.nvim_echo({ { "empty input,enter <cr> exit", "WarningMsg" } }, false, {})
    end
end

function M.get_key_msg(direct)
    state.input = ""
    state.last_change_files = {}
    state.last_change_idx = 0
    state.is_continue = true
    state.direct_file = direct or 0

    local extra_time = 300
    local mode = vim.g.findkey_mode ~= nil and vim.g.findkey_mode or 1
    if mode ~= 0 then
        print("key code detecting(<esc> to cancel)...")
    else
        print("key code detecting(<esc> to cancel,<cr> to ensure)...")
    end

    local leader_nr = vim.fn.char2nr(vim.g.mapleader or "\\")

    while state.is_continue do
        local timer = vim.fn.timer_start(vim.o.timeoutlen + extra_time, on_finish)
        local key = vim.fn.getchar()
        vim.fn.timer_stop(timer)

        if type(key) == "string" then
            if special_keys[key] then
                state.input = state.input .. special_keys[key]
            elseif key == del_key and #state.input > 0 then
                if state.input:sub(-1) == ">" then
                    local idx = state.input:match("^.*()<")
                    state.input = idx and state.input:sub(1, idx - 1) or ""
                else
                    state.input = state.input:sub(1, -2)
                end
            end
        elseif key == 13 then
            if mode == 0 then
                state.is_continue = false
                on_finish()
                return
            end
            if state.is_continue then
                state.input = state.input .. "<c-m>"
            end
        elseif key == 27 then
            state.is_continue = false
            print("cancel operator")
            return
        elseif key < 27 then
            state.input = state.input .. "<c-" .. vim.fn.nr2char(key + 96) .. ">"
        elseif key > 27 and key < 30 then
            state.input = state.input .. "<c-" .. vim.fn.nr2char(key + 64) .. ">"
        elseif key == leader_nr then
            state.input = state.input .. "<leader>"
        elseif key == 32 then
            state.input = state.input .. "<space>"
        else
            state.input = state.input .. vim.fn.nr2char(key)
        end

        if state.is_continue then
            vim.cmd("redraw!")
            print("get key:" .. state.input)
        end
        extra_time = 0
    end
end

return M
