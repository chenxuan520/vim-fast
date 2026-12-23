-- 高亮当前窗口中的十六进制及 rgb/rgba 颜色文本。

local M = {}

local color_regex = "\\v(#[0-9A-Fa-f]{3}([0-9A-Fa-f]{3})?|rgba?\\(\\s*\\d{1,3}\\s*,\\s*\\d{1,3}\\s*,\\s*\\d{1,3}(\\s*,\\s*[01](\\.\\d+)?)?\\s*\\))"

-- 按窗口记录高亮状态：{ [win] = { enabled = bool, buf = int, next_id = int, entries = { [bg] = { hl_group, match_ids, raw_set } } } }
local win_state = {}
local cleanup_registered = false

local function clear_win_state(win)
    local st = win_state[win]
    if not st then
        return
    end
    for _, entry in pairs(st.entries) do
        if vim.api.nvim_win_is_valid(win) then
            for _, mid in ipairs(entry.match_ids) do
                pcall(vim.fn.matchdelete, mid, win)
            end
        end
        pcall(vim.api.nvim_set_hl, 0, entry.hl_group, {})
    end
    win_state[win] = nil
end

local function ensure_cleanup_autocmd()
    if cleanup_registered then
        return
    end
    cleanup_registered = true
    local group = vim.api.nvim_create_augroup("HighlightColorCleanup", { clear = true })
    vim.api.nvim_create_autocmd("WinClosed", {
        group = group,
        callback = function(ev)
            local closed_win = tonumber(ev.match)
            if closed_win then
                clear_win_state(closed_win)
            end
        end,
    })
end

local function clamp255(n)
    local v = tonumber(n) or 0
    if v < 0 then
        return 0
    elseif v > 255 then
        return 255
    end
    return math.floor(v)
end

function M.normalize_color(str)
    -- #RGB
    local r3, g3, b3 = str:match("^#([0-9A-Fa-f])([0-9A-Fa-f])([0-9A-Fa-f])$")
    if r3 then
        return ("#%s%s%s%s%s%s"):format(r3, r3, g3, g3, b3, b3):upper()
    end

    -- #RRGGBB
    local hex6 = str:match("^#([0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f])$")
    if hex6 then
        return "#" .. hex6:upper()
    end

    -- rgb(r,g,b) / rgba(r,g,b,a)
    local r, g, b = str:match("^rgba?%(%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*[,%)]")
    if r and g and b then
        return string.format("#%02X%02X%02X", clamp255(r), clamp255(g), clamp255(b))
    end

    return ""
end

local function define_highlights(win, buf)
    local st = win_state[win]
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

    for _, line in ipairs(lines) do
        local start_col = 0
        while true do
            local m = vim.fn.matchstrpos(line, color_regex, start_col)
            local raw = m[1]
            if raw == "" then
                break
            end
            local bg = M.normalize_color(raw)
            if bg ~= "" then
                local entry = st.entries[bg]
                if not entry then
                    local hl_group = string.format("HlColor%d_%d", st.next_id, win)
                    local fg = (bg == "#000000") and "#FFFFFF" or "#000000"
                    vim.api.nvim_set_hl(0, hl_group, { bg = bg, fg = fg })
                    entry = { hl_group = hl_group, match_ids = {}, raw_set = {} }
                    st.entries[bg] = entry
                    st.next_id = st.next_id + 1
                end
                if not entry.raw_set[raw] then
                    local mid = vim.fn.matchadd(entry.hl_group, "\\V" .. vim.fn.escape(raw, "\\"), 10, -1, { window = win })
                    table.insert(entry.match_ids, mid)
                    entry.raw_set[raw] = true
                end
            end
            start_col = m[3]
        end
    end
end

function M.enable()
    local win = vim.api.nvim_get_current_win()
    local buf = vim.api.nvim_get_current_buf()
    local st = win_state[win]
    if st and st.enabled then
        if st.buf == buf then
            return
        end
        clear_win_state(win)
    end
    ensure_cleanup_autocmd()
    win_state[win] = { enabled = true, buf = buf, next_id = 0, entries = {} }
    define_highlights(win, buf)
end

function M.disable()
    local win = vim.api.nvim_get_current_win()
    local st = win_state[win]
    if not st or not st.enabled then
        return
    end
    clear_win_state(win)
end

return M
