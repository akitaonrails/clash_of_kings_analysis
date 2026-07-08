-- @File:   UnlockFeatureCheck.lua
-- @Desc:   散落表引用 UnlockConditionDetail 的判定封装
--          推荐格式: detailId,阈值 ; 多段用 ; 分隔，段内 id 与阈值用 ,，中间参数同样用 , 分隔
--          例: 60087501,1  或  60087501,423000,5  或  60087501,1;60087502,10
--          兼容旧格式: detailId;阈值 | detailId;参数;阈值（含 | 时仍按旧规则解析整串）

local UnlockExpr = require("unlock_system.UnlockExpr_gen")
local UnlockTrace = require("unlock_system.UnlockTrace")

local UnlockFeatureCheck = {}

UnlockFeatureCheck._parseCache = {}
UnlockFeatureCheck._compiledCache = {}
UnlockFeatureCheck._resultCache = {}
UnlockFeatureCheck.MAX_CACHE_SIZE = 512
UnlockFeatureCheck._cacheSize = {
    parse = 0,
    compiled = 0,
    result = 0,
}

local BUILDING_LEVEL_EXPR = {
    cond_building_level_min = true,
    cond_building_level_max = true,
    cond_building_level_gt = true,
    cond_building_level_lt = true,
    cond_building_level_eq = true,
    cond_building_level_ne = true,
}

local CITY_LEVEL_EXPR = {
    cond_city_level_min = true,
    cond_city_level_max = true,
    cond_city_level_gt = true,
    cond_city_level_lt = true,
    cond_city_level_eq = true,
    cond_city_level_ne = true,
}

local SERVER_OPEN_DAY_EXPR = {
    cond_server_open_day_min = true,
    cond_server_open_day_max = true,
    cond_server_open_day_gt = true,
    cond_server_open_day_lt = true,
    cond_server_open_day_eq = true,
    cond_server_open_day_ne = true,
    cond_server_day_min = true,
    cond_server_day_max = true,
    cond_server_day_gt = true,
    cond_server_day_lt = true,
    cond_server_day_eq = true,
    cond_server_day_ne = true,
}

local function resetCacheBucket(bucketName)
    if bucketName == "parse" then
        UnlockFeatureCheck._parseCache = {}
    elseif bucketName == "compiled" then
        UnlockFeatureCheck._compiledCache = {}
    elseif bucketName == "result" then
        UnlockFeatureCheck._resultCache = {}
    end
    UnlockFeatureCheck._cacheSize[bucketName] = 0
end

local function cacheSet(bucketName, cache, key, value)
    if cache[key] == nil then
        local n = (UnlockFeatureCheck._cacheSize[bucketName] or 0) + 1
        if n > UnlockFeatureCheck.MAX_CACHE_SIZE then
            resetCacheBucket(bucketName)
            cache = bucketName == "parse" and UnlockFeatureCheck._parseCache
                or bucketName == "compiled" and UnlockFeatureCheck._compiledCache
                or UnlockFeatureCheck._resultCache
            n = 1
        end
        UnlockFeatureCheck._cacheSize[bucketName] = n
    end
    cache[key] = value
    return value
end

function UnlockFeatureCheck.clearCache()
    resetCacheBucket("parse")
    resetCacheBucket("compiled")
    resetCacheBucket("result")
end

local function trim(s)
    if not s then
        return ""
    end
    s = string.gsub(s, "^%s+", "")
    s = string.gsub(s, "%s+$", "")
    return s
end

--- 解析一段：innerSep 为段内分隔符 ";"（旧）或 ","（新）
local function parseSegmentWithSep(segment, innerSep)
    segment = trim(segment)
    if segment == "" then
        return nil
    end
    local pattern = innerSep == ";" and "([^;]+)" or "([^,]+)"
    local fields = {}
    for piece in string.gmatch(segment, pattern) do
        table.insert(fields, trim(piece))
    end
    if #fields < 2 then
        return nil
    end
    local params = {}
    if #fields >= 3 then
        for idx = 2, #fields - 1 do
            table.insert(params, fields[idx])
        end
    end
    return {
        detail_id = fields[1],
        threshold = tonumber(fields[#fields]) or 0,
        params = params,
    }
end

function UnlockFeatureCheck.parseScatterSpec(spec)
    if type(spec) ~= "string" or spec == "" then
        return {}
    end
    spec = trim(spec)
    local cached = UnlockFeatureCheck._parseCache[spec]
    if cached then
        return cached
    end

    local list = {}

    local topChunks = {}
    if string.find(spec, "|", 1, true) then
        for part in string.gmatch(spec, "([^|]+)") do
            local s = trim(part)
            if s ~= "" then
                table.insert(topChunks, s)
            end
        end
    elseif string.find(spec, ",", 1, true) then
        for part in string.gmatch(spec, "([^;]+)") do
            local s = trim(part)
            if s ~= "" then
                table.insert(topChunks, s)
            end
        end
    else
        table.insert(topChunks, spec)
    end

    for _, chunk in ipairs(topChunks) do
        local innerSep = string.find(chunk, ",", 1, true) and "," or ";"
        local seg = parseSegmentWithSep(chunk, innerSep)
        if seg then
            table.insert(list, seg)
        end
    end
    return cacheSet("parse", UnlockFeatureCheck._parseCache, spec, list)
end

local function getDetailRow(detailDb, detailId)
    detailId = tostring(detailId or "")
    if detailDb then
        return detailDb[detailId] or detailDb[tonumber(detailId)]
    end
    return nil
end

local function buildExprCond(segment, exprKey)
    local cond = {
        target_value = segment.threshold,
    }
    if exprKey == "cond_building_level_min"
        or exprKey == "cond_building_level_max"
        or exprKey == "cond_building_level_gt"
        or exprKey == "cond_building_level_lt"
        or exprKey == "cond_building_level_eq"
        or exprKey == "cond_building_level_ne"
    then
        local pid = tonumber(segment.params[1])
        if pid then
            cond.building_type_id = pid
        end
    end
    return cond
end

local function compileScatterSpec(scatterSpec, detailDb, scatterSegments)
    local specCacheKey = type(scatterSpec) == "string" and trim(scatterSpec) or ""
    if specCacheKey == "" and type(scatterSegments) == "table" then
        specCacheKey = tostring(scatterSegments)
    end
    local cacheKey = tostring(detailDb or "") .. "|" .. specCacheKey
    local cached = UnlockFeatureCheck._compiledCache[cacheKey]
    if cached then
        return cached
    end

    local segments = type(scatterSegments) == "table"
        and scatterSegments
        or UnlockFeatureCheck.parseScatterSpec(scatterSpec)
    if #segments == 0 then
        return cacheSet("compiled", UnlockFeatureCheck._compiledCache, cacheKey, {
            ok = false,
            failed = {
                reason = "empty_scatter_spec",
                scatter_spec = scatterSpec,
            },
        })
    end

    local evalItems = {}
    for _, seg in ipairs(segments) do
        local row = getDetailRow(detailDb, seg.detail_id)
        if not row then
            return cacheSet("compiled", UnlockFeatureCheck._compiledCache, cacheKey, {
                ok = false,
                failed = {
                    reason = "detail_row_not_found",
                    detail_id = seg.detail_id,
                    scatter_spec = scatterSpec,
                },
            })
        end
        local conditionRowId = tostring(row.condition_id or "")
        if conditionRowId == "" then
            return cacheSet("compiled", UnlockFeatureCheck._compiledCache, cacheKey, {
                ok = false,
                failed = {
                    reason = "missing_condition_id_on_detail_row",
                    detail_id = seg.detail_id,
                    detail_row = row,
                    scatter_spec = scatterSpec,
                },
            })
        end

        local exprKey = UnlockExpr.CONDITION_ROWS[conditionRowId]
        if type(exprKey) ~= "string" or exprKey == "" then
            return cacheSet("compiled", UnlockFeatureCheck._compiledCache, cacheKey, {
                ok = false,
                failed = {
                    reason = "unknown_condition_mapping",
                    condition_row_id = conditionRowId,
                    detail_id = seg.detail_id,
                    detail_row = row,
                    scatter_spec = scatterSpec,
                },
            })
        end

        local fn = UnlockExpr[exprKey]
        if type(fn) ~= "function" then
            return cacheSet("compiled", UnlockFeatureCheck._compiledCache, cacheKey, {
                ok = false,
                failed = {
                    reason = "missing_expr_impl",
                    expr_key = exprKey,
                    condition_row_id = conditionRowId,
                    detail_id = seg.detail_id,
                    scatter_spec = scatterSpec,
                },
            })
        end

        local orderNum = tonumber(row.order) or 1
        table.insert(evalItems, {
            segment = seg,
            detail = row,
            order_num = orderNum,
            condition_row_id = conditionRowId,
            expr_key = exprKey,
            fn = fn,
            cond = buildExprCond(seg, exprKey),
        })
    end

    table.sort(evalItems, function(a, b)
        return a.order_num < b.order_num
    end)

    local maxOrderPresent = evalItems[1].detail
    local maxOrd = evalItems[1].order_num
    for _, it in ipairs(evalItems) do
        if it.order_num > maxOrd then
            maxOrd = it.order_num
            maxOrderPresent = it.detail
        end
    end

    return cacheSet("compiled", UnlockFeatureCheck._compiledCache, cacheKey, {
        ok = true,
        eval_items = evalItems,
        max_order_present = maxOrderPresent,
    })
end

local function getCtxBuildingLevel(ctx, buildingTypeId)
    local tbl = ctx and ctx.buildingLevels
    if type(tbl) == "table" and tbl[buildingTypeId] ~= nil then
        return tonumber(tbl[buildingTypeId]) or 0
    end
    local lv = FunBuildController:call("getBuildLvByType", buildingTypeId)
    return tonumber(lv) or 0
end

local function getCtxCityLevel(ctx)
    if ctx and ctx.cityLevel ~= nil then
        return tonumber(ctx.cityLevel) or 0
    end
    local main = tonumber(FunBuildController:call("getMainCityLv")) or 0
    local honor = tonumber(FunBuildController:call("getMainCityHonorLv")) or 0
    return main + honor
end

local function getCtxServerOpenDay(ctx)
    if ctx and (ctx.serverOpenDay ~= nil or ctx.serverDay ~= nil) then
        return tonumber(ctx.serverOpenDay or ctx.serverDay) or 0
    end
    local gd = GlobalData:call("shared")
    if not gd then
        return 0
    end
    local serverOpenTime = tonumber(gd:getProperty("serverOpenTimeForUser")) or 0
    local now = tonumber(GlobalData:call("getTimeStamp")) or 0
    local secondsPerDay = (type(Seconds_Per_Day) == "number" and Seconds_Per_Day) or 86400
    local openServerMidnight = serverOpenTime - (serverOpenTime % secondsPerDay)
    local currentMidnight = now - (now % secondsPerDay)
    return math.floor((currentMidnight - openServerMidnight) / secondsPerDay) + 1
end

local function buildResultCacheKey(scatterSpec, compiled, ctx)
    local parts = { tostring(scatterSpec or "") }
    for _, it in ipairs(compiled.eval_items or {}) do
        local exprKey = it.expr_key
        if BUILDING_LEVEL_EXPR[exprKey] then
            local bt = tonumber(it.cond and it.cond.building_type_id) or 0
            parts[#parts + 1] = "b:" .. tostring(bt) .. "=" .. tostring(getCtxBuildingLevel(ctx, bt))
        elseif CITY_LEVEL_EXPR[exprKey] then
            parts[#parts + 1] = "city=" .. tostring(getCtxCityLevel(ctx))
        elseif SERVER_OPEN_DAY_EXPR[exprKey] then
            parts[#parts + 1] = "serverDay=" .. tostring(getCtxServerOpenDay(ctx))
        else
            return nil
        end
    end
    return table.concat(parts, "|")
end

--- @param scatterSpec string
--- @param ctx table
--- @param detailDb table UnlockConditionDetailStore 或测试注入的 plain table
--- @param scatterSegments table 已解析好的 { { detail_id=, threshold=, params= }, ... }
--- @return result table see UnlockController.checkWithDetail comments
function UnlockFeatureCheck.evaluate(scatterSpec, ctx, detailDb, scatterSegments)
    UnlockTrace.print("feature_eval_enter", "scatter=" .. tostring(scatterSpec or ""))
    local compiled = compileScatterSpec(scatterSpec, detailDb, scatterSegments)
    if not compiled.ok then
        UnlockTrace.print("feature_eval_done", "unlocked=false", "reason=" .. tostring(compiled.failed.reason))
        return {
            unlocked = false,
            failed = compiled.failed,
            scatter_spec = scatterSpec,
        }
    end

    local resultCacheKey = buildResultCacheKey(scatterSpec, compiled, ctx or {})
    if resultCacheKey then
        local cachedResult = UnlockFeatureCheck._resultCache[resultCacheKey]
        if cachedResult then
            return cachedResult
        end
    end

    for _, it in ipairs(compiled.eval_items) do
        local row = it.detail
        local seg = it.segment
        local exprKey = it.expr_key
        local passed, current = it.fn(it.cond, ctx or {})

        if not passed then
            UnlockTrace.print(
                "feature_eval_done",
                "unlocked=false",
                "reason=condition_not_met",
                "expr_key=" .. tostring(exprKey),
                "detail_id=" .. tostring(seg.detail_id),
                "threshold=" .. tostring(seg.threshold),
                "current=" .. tostring(current)
            )
            local result = {
                unlocked = false,
                failed = {
                    reason = "condition_not_met",
                    detail_row = row,
                    detail_id = seg.detail_id,
                    segment = seg,
                    expr_key = exprKey,
                    condition_row_id = it.condition_row_id,
                    threshold = seg.threshold,
                    current_value = current,
                    locked_show_type = tostring(row.locked_show_type or "1"),
                    lock_dialog = row.lock_dialog,
                },
                scatter_spec = scatterSpec,
            }
            if resultCacheKey then
                return cacheSet("result", UnlockFeatureCheck._resultCache, resultCacheKey, result)
            end
            return result
        end
    end

    UnlockTrace.print(
        "feature_eval_done",
        "unlocked=true",
        "present_detail_id=" .. tostring(compiled.max_order_present and compiled.max_order_present.id or "")
    )
    local result = {
        unlocked = true,
        failed = nil,
        scatter_spec = scatterSpec,
        unlock_present_detail = compiled.max_order_present,
    }
    if resultCacheKey then
        return cacheSet("result", UnlockFeatureCheck._resultCache, resultCacheKey, result)
    end
    return result
end

return UnlockFeatureCheck
