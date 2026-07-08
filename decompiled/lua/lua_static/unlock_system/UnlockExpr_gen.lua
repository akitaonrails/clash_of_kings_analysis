-- @File:   UnlockExpr_gen.lua
-- @Desc:   解锁条件函数表 — 由 generate_unlock_from_luaxml.py 生成
-- @Source: luaxml_unlock_condition.lua

-- @Note:   function(cond, ctx) -> passed(boolean), currentValue(number)

local DataSource = require("unlock_system.UnlockDataSource")

local UnlockExpr = {}

UnlockExpr.CONDITION_ROWS = {
    ["60087251"] = "cond_building_level_min",
    ["60087252"] = "cond_building_level_max",
    ["60087253"] = "cond_building_level_gt",
    ["60087254"] = "cond_building_level_lt",
    ["60087255"] = "cond_building_level_eq",
    ["60087256"] = "cond_building_level_ne",
    ["60087257"] = "cond_city_level_min",
    ["60087258"] = "cond_city_level_max",
    ["60087259"] = "cond_city_level_gt",
    ["60087260"] = "cond_city_level_lt",
    ["60087261"] = "cond_city_level_eq",
    ["60087262"] = "cond_city_level_ne",
    ["60087263"] = "cond_server_open_day_min",
    ["60087264"] = "cond_server_open_day_max",
    ["60087265"] = "cond_server_open_day_gt",
    ["60087266"] = "cond_server_open_day_lt",
    ["60087267"] = "cond_server_open_day_eq",
    ["60087268"] = "cond_server_open_day_ne",
}

local function buildingTypeId(cond)
    return tonumber(cond and cond.building_type_id)
end

-- ========== buildingLevel ==========

UnlockExpr.cond_building_level_min = function(cond, ctx)
    local bt = buildingTypeId(cond)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getBuildingLevel(bt, ctx or {})
    return current >= t, current
end

UnlockExpr.cond_building_level_max = function(cond, ctx)
    local bt = buildingTypeId(cond)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getBuildingLevel(bt, ctx or {})
    return current <= t, current
end

UnlockExpr.cond_building_level_gt = function(cond, ctx)
    local bt = buildingTypeId(cond)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getBuildingLevel(bt, ctx or {})
    return current > t, current
end

UnlockExpr.cond_building_level_lt = function(cond, ctx)
    local bt = buildingTypeId(cond)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getBuildingLevel(bt, ctx or {})
    return current < t, current
end

UnlockExpr.cond_building_level_eq = function(cond, ctx)
    local bt = buildingTypeId(cond)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getBuildingLevel(bt, ctx or {})
    return current == t, current
end

UnlockExpr.cond_building_level_ne = function(cond, ctx)
    local bt = buildingTypeId(cond)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getBuildingLevel(bt, ctx or {})
    return current ~= t, current
end

-- ========== cityLevel ==========

UnlockExpr.cond_city_level_eq = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getCityLevel(ctx or {})
    return current == t, current
end

UnlockExpr.cond_city_level_gt = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getCityLevel(ctx or {})
    return current > t, current
end

UnlockExpr.cond_city_level_lt = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getCityLevel(ctx or {})
    return current < t, current
end

UnlockExpr.cond_city_level_max = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getCityLevel(ctx or {})
    return current <= t, current
end

UnlockExpr.cond_city_level_min = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getCityLevel(ctx or {})
    return current >= t, current
end

UnlockExpr.cond_city_level_ne = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getCityLevel(ctx or {})
    return current ~= t, current
end

-- ========== serverOpenDay ==========

UnlockExpr.cond_server_open_day_eq = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getServerOpenDay(ctx or {})
    return current == t, current
end

UnlockExpr.cond_server_open_day_gt = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getServerOpenDay(ctx or {})
    return current > t, current
end

UnlockExpr.cond_server_open_day_lt = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getServerOpenDay(ctx or {})
    return current < t, current
end

UnlockExpr.cond_server_open_day_max = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getServerOpenDay(ctx or {})
    return current <= t, current
end

UnlockExpr.cond_server_open_day_min = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getServerOpenDay(ctx or {})
    return current >= t, current
end

UnlockExpr.cond_server_open_day_ne = function(cond, ctx)
    local t = tonumber(cond and cond.target_value) or 0
    local current = DataSource.getServerOpenDay(ctx or {})
    return current ~= t, current
end

-- 兼容散落表 cond_server_day_* （与 cond_server_open_day_* 等价）
UnlockExpr.cond_server_day_eq = UnlockExpr.cond_server_open_day_eq
UnlockExpr.cond_server_day_gt = UnlockExpr.cond_server_open_day_gt
UnlockExpr.cond_server_day_lt = UnlockExpr.cond_server_open_day_lt
UnlockExpr.cond_server_day_max = UnlockExpr.cond_server_open_day_max
UnlockExpr.cond_server_day_min = UnlockExpr.cond_server_open_day_min
UnlockExpr.cond_server_day_ne = UnlockExpr.cond_server_open_day_ne

return UnlockExpr
