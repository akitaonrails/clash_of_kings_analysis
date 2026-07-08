-- @File:   UnlockDataSource.lua
-- @Desc:   解锁系统数据源 (前端维护)
-- @Note:   取值与 luaxml_unlock_condition.lua 中的 value_field 语义对齐:
--            value_field "1" -> 任意建筑等级 (FunBuildController getBuildLvByType)
--            value_field "0" -> cityLevel / serverOpenDay (与主城、开服时间)

local UnlockDataSource = {}

local function _secondsPerDay()
    return (type(Seconds_Per_Day) == "number" and Seconds_Per_Day) or 86400
end

-- 主城等级（大本等级 + 荣誉等级，与 FunOpenController:getMainCityLv 一致）
function UnlockDataSource.getCityLevel(ctx)
    if ctx and ctx.cityLevel ~= nil then
        return tonumber(ctx.cityLevel) or 0
    end
    local main = tonumber(FunBuildController:call("getMainCityLv")) or 0
    local honor = tonumber(FunBuildController:call("getMainCityHonorLv")) or 0
    return main + honor
end

-- 开服天数（与 FunOpenController:initData 中 severOpenDays 计算方式一致）
function UnlockDataSource.getServerOpenDay(ctx)
    if ctx and (ctx.serverOpenDay ~= nil or ctx.serverDay ~= nil) then
        return tonumber(ctx.serverOpenDay or ctx.serverDay) or 0
    end
    local gd = GlobalData:call("shared")
    if not gd then
        return 0
    end
    local serverOpenTime = tonumber(gd:getProperty("serverOpenTimeForUser")) or 0
    local now = tonumber(GlobalData:call("getTimeStamp")) or 0
    local secondsPerDay = _secondsPerDay()
    local openServerMidnight = serverOpenTime - (serverOpenTime % secondsPerDay)
    local currentMidnight = now - (now % secondsPerDay)
    return math.floor((currentMidnight - openServerMidnight) / secondsPerDay) + 1 -- 开服天数从第1天开始
end

-- getServerDay 别名，兼容旧散落表写法
function UnlockDataSource.getServerDay(ctx)
    return UnlockDataSource.getServerOpenDay(ctx)
end

--[[
    任意建筑等级（建筑类型 ID，通常为等级 0 对应类型 id，与工程内 unlock 写法一致）

    ctx.buildingLevels[buildingTypeId] 可注入覆盖（异步/测试）。
]]
function UnlockDataSource.getBuildingLevel(buildingTypeId, ctx)
    buildingTypeId = tonumber(buildingTypeId)
    if not buildingTypeId then
        return 0
    end

    local tbl = ctx and ctx.buildingLevels
    if type(tbl) == "table" and tbl[buildingTypeId] ~= nil then
        return tonumber(tbl[buildingTypeId]) or 0
    end

    local lv = FunBuildController:call("getBuildLvByType", buildingTypeId)
    return tonumber(lv) or 0
end

function UnlockDataSource.getPlayerLevel(ctx)
    if ctx and ctx.playerLevel ~= nil then
        return tonumber(ctx.playerLevel) or 0
    end
    return 0
end

return UnlockDataSource
