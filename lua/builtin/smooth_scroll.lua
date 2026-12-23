local M = {}

local hrtime = (vim.uv or vim.loop).hrtime

local function scroll(dir, dist, duration, speed)
    speed = speed or 1
    duration = duration or 0
    local steps = math.floor((dist or 0) / speed)
    local seq = dir == "d"
            and vim.api.nvim_replace_termcodes(speed .. "<C-e>" .. speed .. "j", true, false, true)
        or vim.api.nvim_replace_termcodes(speed .. "<C-y>" .. speed .. "k", true, false, true)

    for _ = 1, steps do
        local start_ns = hrtime()
        vim.cmd("normal! " .. seq)
        vim.cmd("redraw")
        local elapsed_ms = (hrtime() - start_ns) / 1e6
        local snooze = math.floor(duration - elapsed_ms)
        if snooze > 0 then
            vim.cmd("sleep " .. snooze .. "m")
        end
    end
end

function M.up(dist, duration, speed)
    scroll("u", dist, duration, speed)
end

function M.down(dist, duration, speed)
    scroll("d", dist, duration, speed)
end

return M
