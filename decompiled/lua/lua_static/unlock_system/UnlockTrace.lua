-- @Desc: 解锁流程调试输出前缀固定为 @@@unclock_（默认关闭，见 UnlockTrace.ENABLED / _G.UNLOCK_TRACE_ON）

local PREFIX = "@@@unclock_"

local UnlockTrace = {}

--- 代码内默认关闭；临时调试可在 Lua 控制台执行： _G.UNLOCK_TRACE_ON = true
UnlockTrace.ENABLED = false
UnlockTrace.FORCE_DISABLED = true

function UnlockTrace.setEnabled(v)
    UnlockTrace.ENABLED = not not v
end

function UnlockTrace.isOutputOn()
    if UnlockTrace.FORCE_DISABLED then
        return false
    end
    return UnlockTrace.ENABLED == true or rawget(_G, "UNLOCK_TRACE_ON") == true
end

local function trunc(s, maxLen)
    maxLen = tonumber(maxLen) or 220
    if maxLen < 16 then
        maxLen = 220
    end

    local st = ""
    local okTs = pcall(function()
        if s == nil then
            st = "nil"
        else
            st = tostring(s)
        end
    end)
    if not okTs then
        st = "<?err_tostring>"
    end
    if type(st) ~= "string" then
        st = "<nonstring_after_tostring>"
    end

    local lenOk, n = pcall(function()
        return #st
    end)
    if not lenOk or type(n) ~= "number" then
        return "<?err_len>"
    end
    if n <= maxLen then
        return st
    end

    local subOk, out = pcall(function()
        return string.sub(st, 1, maxLen) .. "...<len=" .. tostring(n) .. ">"
    end)
    if not subOk then
        return st
    end
    return out
end

--- @param tag short tag without prefix, e.g. "ctrl_check"
function UnlockTrace.print(tag, ...)
    if not UnlockTrace.isOutputOn() then
        return
    end

    -- Lua 5.1：嵌套函数内不能直接用 ...；且 {...} 中间含 nil 时 # 不可靠，用 select 展开
    local argc = select("#", ...)
    local argv = {}
    for i = 1, argc do
        argv[i] = select(i, ...)
    end

    local okOuter, errOuter = pcall(function()
        local pieces = {}
        local head = PREFIX .. tostring(tag == nil and "" or tag)
        pieces[1] = head

        for i = 1, argc do
            pieces[#pieces + 1] = trunc(argv[i], nil)
        end

        local cok, line = pcall(function()
            return table.concat(pieces, " | ")
        end)
        if not cok then
            line = head .. " | <?err_concat>"
        end

        local pok, perr = pcall(print, line)
        if not pok then
            pcall(print, PREFIX .. "trace_print_failed", trunc(perr))
        end
    end)

    if not okOuter then
        pcall(print, PREFIX .. "trace_fatal", tostring(errOuter))
    end
end

return UnlockTrace
