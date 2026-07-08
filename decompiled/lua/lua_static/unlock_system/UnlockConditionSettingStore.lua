-- @File:   UnlockConditionSettingStore.lua
-- @Desc:   luaxml_unlock_condition_setting 表的读取与解析模块
--          该表用于管理散落功能（无法或不好在常规配置中设置）的解锁条件
--          不与 UnlockController 控制链路直接耦合，仅提供数据读取与格式转换
--
--          半持久化策略: 全表与解析结果在模块 upvalue 中缓存，
--          游戏进程存活期间只加载/解析一次，不做本地存档。
--
--          k1 字段有两种格式:
--            简单式:     "detail_id,threshold"                (如 60087510,20)
--            等级分段式: "level:detail_id,threshold|..."       (如 1:60087507,1|2:60087507,1|...)
--                        等级分段式需要按 level 提取对应段，不能直接丢给解锁控制

local UnlockTrace = require("unlock_system.UnlockTrace")

local M = {}

local GROUP = "luaxml_unlock_condition_setting"

local _allRows = nil          -- 全表缓存 { [name] = row }

-- ============== 内部工具 ==============

local function trim(s)
    if not s or type(s) ~= "string" then
        return ""
    end
    s = string.gsub(s, "^%s+", "")
    s = string.gsub(s, "%s+$", "")
    return s
end

--- 惰性加载全表
local function ensureLoaded()
    if _allRows then
        return _allRows
    end
    _allRows = {}

    local ok, data = pcall(function()
        return luaXmlController:getGroupByKey(GROUP)
    end)
    if not ok or type(data) ~= "table" then
        UnlockTrace.print("setting_store_load", "result=fail", "reason=load_error")
        return _allRows
    end
    for id, row in pairs(data) do
        if type(row) == "table" and row.name and row.name ~= "" then
            _allRows[row.name] = row
        end
    end

    local count = 0
    for _ in pairs(_allRows) do count = count + 1 end
    UnlockTrace.print("setting_store_load", "result=ok", "row_count=" .. tostring(count))
    return _allRows
end

-- ============== 基础查询 ==============

--- 按 name 获取原始行
--- @param name string 配置 name (如 "dragon_words_classify_unlock_condition")
--- @return table|nil 原始行
function M.getRowByName(name)
    ensureLoaded()
    if type(name) ~= "string" or name == "" then
        return nil
    end
    return _allRows[name]
end

-- ============== k1 读取 ==============

--- 按 name 获取 k1 散落串（原样返回，适用于简单式）
--- 返回的字符串可直接作为 scatter_spec_detail 传入 UnlockController:checkWithDetail
--- @param name string 配置 name
--- @return string k1 散落串，未找到返回 ""
function M.getScatterByName(name)
    local row = M.getRowByName(name)
    if not row then
        return ""
    end
    return trim(row.k1 or "")
end

-- ============== 等级分段式专用 ==============

--- 解析等级分段式 k1: "level:detail_id,threshold|level:detail_id,threshold|..."
--- @param raw string 原始 k1 串
--- @return table { [level_number] = { level=N, detail_id=S, threshold=N, scatter=string }, ... }
function M.parseK1LevelMap(raw)
    raw = trim(raw)
    if raw == "" then
        return {}
    end
    local map = {}
    for part in string.gmatch(raw, "([^|]+)") do
        part = trim(part)
        if part ~= "" then
            local colonPos = string.find(part, ":", 1, true)
            if colonPos and colonPos >= 2 then
                local levelStr = trim(string.sub(part, 1, colonPos - 1))
                local rest = trim(string.sub(part, colonPos + 1))
                local level = tonumber(levelStr)
                if level and rest ~= "" then
                    local fields = {}
                    for f in string.gmatch(rest, "([^,]+)") do
                        table.insert(fields, trim(f))
                    end
                    map[level] = {
                        level = level,
                        detail_id = fields[1] or "",
                        threshold = tonumber(fields[#fields]) or 0,
                        scatter = rest,
                    }
                end
            end
        end
    end
    return map
end

--- 按 name + level 获取该等级对应的散落段（解析结果半持久化缓存）
--- 专用于 60088001 (dragon_words_classify_unlock_condition) 等等级分段式配置
--- 返回的 scatter 字符串可直接作为 scatter_spec_detail 传入 UnlockController:checkWithDetail
--- @param name  string 配置 name
--- @param level number 等级
--- @return string|nil scatter 散落段 (如 "60087507,8")，未找到返回 nil
--- @return table|nil  结构化数据 { level, detail_id, threshold, scatter }
function M.getScatterByLevel(name, level)
    local parsed = M.getParsedK1(name)
    if parsed.type ~= "level_map" or not parsed.levels then
        return nil, nil
    end
    level = tonumber(level)
    if not level then
        return nil, nil
    end
    local entry = parsed.levels[level]
    if not entry then
        UnlockTrace.print(
            "setting_store_level_miss",
            "name=" .. tostring(name),
            "level=" .. tostring(level)
        )
        return nil, nil
    end
    return entry.scatter, entry
end

-- ============== k1 通用解析 ==============

--- 解析 k1 原始串为结构化 table
--- 自动识别等级分段式 / 简单式两种格式
--- @param raw string k1 原始串
--- @return table
---   等级分段式: { type="level_map", levels={ [lv]={ level, detail_id, threshold, scatter } } }
---   简单式:     { type="simple", scatter=string }
function M.parseK1(raw)
    raw = trim(raw)
    if raw == "" then
        return { type = "empty", scatter = "" }
    end

    if string.find(raw, ":", 1, true) then
        return {
            type = "level_map",
            levels = M.parseK1LevelMap(raw),
        }
    end

    return {
        type = "simple",
        scatter = raw,
    }
end

--- 按 name 获取解析后的 k1 结构（惰性缓存）
--- @param name string 配置 name
--- @return table parseK1 的返回结构
function M.getParsedK1(name)
    local row = M.getRowByName(name)
    if not row then
        return { type = "empty", scatter = "" }
    end
    if row._parsedK1 then
        return row._parsedK1
    end
    local parsed = M.parseK1(row.k1 or "")
    row._parsedK1 = parsed
    return parsed
end

-- ============== 缓存管理 ==============

--- 清理所有缓存（全表 + 解析缓存），下次调用时重新加载
--- 一般不需要调用，除非策划表热更新
function M.purgeCache()
    _allRows = nil
end

return M
