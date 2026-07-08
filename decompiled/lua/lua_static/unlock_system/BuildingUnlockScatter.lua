-- @File:   BuildingUnlockScatter.lua
-- @Desc:   building 散表 unlock_condition（仅一层包装，内侧散落与 UnlockFeatureCheck 完全一致）：
--          多等级用 | 分段，每段「建筑等级 : 散落串」；同级多条写在散落串里，用 ; 连接。
--          例: 3:60087501,115;60087501,115|10:60087501,115;60087501,115
--          散落串原样交给 UnlockController.checkWithDetail
--          惰性缓存：按建筑类型 buildType（FUN_BUILD_*）读表

local UnlockController = require("unlock_system.UnlockController")
local UnlockFeatureCheck = require("unlock_system.UnlockFeatureCheck")
local UnlockTrace = require("unlock_system.UnlockTrace")

local M = {}

M._parsedByBuildType = {}

local function trim(s)
    if not s or type(s) ~= "string" then
        return ""
    end
    s = string.gsub(s, "^%s+", "")
    s = string.gsub(s, "%s+$", "")
    return s
end

--- @return map[level] = { scatter_spec=string, scatter_segments=table }；无法解析的片段跳过；全无有效段时得 {}
function M.parseBuildingUnlockCondition(raw)
    raw = trim(raw)
    local map = {}
    if raw == "" then
        return map
    end

    local function ingestSegment(seg)
        seg = trim(seg)
        if seg == "" then
            return
        end
        local colonPos = string.find(seg, ":", 1, true)
        if not colonPos or colonPos < 2 then
            return
        end
        local levelStr = trim(string.sub(seg, 1, colonPos - 1))
        local scatter = trim(string.sub(seg, colonPos + 1))
        if scatter == "" then
            return
        end
        local level = tonumber(levelStr)
        if level == nil then
            return
        end
        map[level] = {
            scatter_spec = scatter,
            scatter_segments = UnlockFeatureCheck.parseScatterSpec(scatter),
        }
    end

    if string.find(raw, "|", 1, true) then
        for part in string.gmatch(raw, "([^|]+)") do
            ingestSegment(part)
        end
    else
        ingestSegment(raw)
    end

    return map
end

local function fetchRawFromScatter(buildType)
    local key = tostring(buildType or "")
    if key == "" then
        return ""
    end
    local ok, v = pcall(function()
        if CCCommonUtilsForLua and type(CCCommonUtilsForLua.call) == "function" then
            return CCCommonUtilsForLua:call("getPropByIdGroup", "building", key, "unlock_condition")
        end
        if CCCommonUtilsForLua and type(CCCommonUtilsForLua.getPropByIdGroup) == "function" then
            return CCCommonUtilsForLua:getPropByIdGroup("building", key, "unlock_condition")
        end
        return ""
    end)
    if not ok or v == nil or type(v) ~= "string" then
        return ""
    end
    return trim(v)
end

--- 惰性加载并缓存 LV -> 明细散落串
function M.getLevelScatterMap(buildType)
    local key = tostring(buildType or "")
    local cached = M._parsedByBuildType[key]
    if cached ~= nil then
        local nc = 0
        if cached then
            for _ in pairs(cached) do
                nc = nc + 1
            end
        end
        UnlockTrace.print("building_scatter_cache", "hit", "buildType=" .. key, "level_count=" .. tostring(nc))
        return cached
    end
    UnlockTrace.print("building_scatter_cache", "miss_load", "buildType=" .. key)
    local raw = fetchRawFromScatter(buildType)
    UnlockTrace.print("building_scatter_raw", "buildType=" .. key, "raw=" .. tostring(raw))
    local parsed
    if raw == "" then
        parsed = {}
    else
        parsed = M.parseBuildingUnlockCondition(raw)
        if next(parsed) == nil then
            parsed = {}
        end
    end
    M._parsedByBuildType[key] = parsed
    local nLevels = 0
    if parsed then
        for _ in pairs(parsed) do
            nLevels = nLevels + 1
        end
    end
    UnlockTrace.print(
        "building_scatter_parsed",
        "buildType=" .. key,
        "raw_len=" .. tostring(#raw),
        "level_count=" .. tostring(nLevels)
    )
    return parsed
end

--- 当前建筑等级对应的散落串。
--- nil：要么 building 未配任何解锁段（空表），要么当前等级无对应段（调用方区分，见 hasAnyUnlockRuleForBuildType）。
function M.getScatterSpecForLevel(buildType, buildLevel)
    buildLevel = tonumber(buildLevel) or 0
    UnlockTrace.print("building_pick_spec", "buildType=" .. tostring(buildType), "buildLevel=" .. tostring(buildLevel))
    local map = M.getLevelScatterMap(buildType)
    if not map or next(map) == nil then
        UnlockTrace.print("building_pick_spec_done", "spec=nil", "reason=no_map")
        return nil
    end
    local item = map[buildLevel]
    local spec = type(item) == "table" and item.scatter_spec or item
    if spec == nil or spec == "" then
        UnlockTrace.print("building_pick_spec_done", "spec=nil", "reason=no_rule_for_level")
        return nil
    end
    UnlockTrace.print("building_pick_spec_done", "spec=" .. tostring(spec))
    return spec, type(item) == "table" and item.scatter_segments or nil
end

--- 该建筑类型是否在 building.unlock_condition 中配置了至少一条「等级→散落」规则
function M.hasAnyUnlockRuleForBuildType(buildType)
    local map = M.getLevelScatterMap(buildType)
    return map ~= nil and next(map) ~= nil
end

function M.checkScatterPassed(scatterSpec, scatterSegments)
    if not scatterSpec or scatterSpec == "" then
        UnlockTrace.print("building_check_scatter", "passed=false", "reason=empty_spec")
        return false
    end
    local passed = UnlockController.getInstance():checkWithDetail({
        scatter_spec_detail = scatterSpec,
        scatter_segments = scatterSegments,
    })
    UnlockTrace.print("building_check_scatter", "passed=" .. tostring(passed == true), "scatter=" .. tostring(scatterSpec))
    return passed == true
end

return M
