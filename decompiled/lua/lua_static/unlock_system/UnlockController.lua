-- @File:   UnlockController.lua
-- @Desc:   解锁系统统一调用入口 (单例)
-- @Note:   - Lua : checkWithDetail(明细 id 散落)
--          - C++ : _gOnUnlockEvent("unlock.check_detail", dict)
--          - 明细 dict: scatter_spec_detail, detail_db 可选；事件 unlock.result_detail / unlock.unlocked
--          - 全局开关 lua key: unlock_condition（isFunOpenByKey 为真才走条件/缓存/unlock.unlocked）

local UnlockFeatureCheck = require("unlock_system.UnlockFeatureCheck")
local UnlockConditionDetailStore = require("unlock_system.UnlockConditionDetailStore")
local UnlockTrace = require("unlock_system.UnlockTrace")

local UnlockController = {}
UnlockController.__index = UnlockController

local _instance = nil

-- 上次打印的开关快照，避免重复刷屏；变化时打一条 ctrl_switch_state
local _lastUnlockSwitchLogKey = nil

--- 服务端功能开关：`unlock_condition` 为 true 时启用整条解锁链路；关闭时不解析条件、不改缓存、不派发 unlock.*
function UnlockController.isUnlockConditionEnabled()
    local en = false
    local reason = "isFunOpenByKey"

    if not CCCommonUtilsForLua then
        reason = "no_CCCommonUtilsForLua"
    else
        local ok, on = pcall(function()
            if type(CCCommonUtilsForLua.isFunOpenByKey) == "function" then
                return CCCommonUtilsForLua:isFunOpenByKey("unlock_condition")
            end
            if type(CCCommonUtilsForLua.call) == "function" then
                return CCCommonUtilsForLua:call("isFunOpenByKey", "unlock_condition")
            end
            return false
        end)
        if not ok then
            reason = "pcall_fail"
        else
            en = on and true or false
        end
    end

    local snap = tostring(en) .. "|" .. reason
    if snap ~= _lastUnlockSwitchLogKey then
        _lastUnlockSwitchLogKey = snap
        UnlockTrace.print(
            "ctrl_switch_state",
            "key=unlock_condition",
            "enabled=" .. tostring(en),
            "reason=" .. reason
        )
    end

    return en
end

--- 只适用于通用的配置解析，有特殊需求要在功能内重写。
function UnlockController.fetchUnlockScatter(baseId, xmlName)
    local key = tostring(baseId or "")
    if key == "" then
        return ""
    end
    local ok, value = pcall(function()
        if CCCommonUtilsForLua and CCCommonUtilsForLua.call then
            return CCCommonUtilsForLua:call("getPropByIdGroup", xmlName, key, "unlock_condition")
        end
        if CCCommonUtilsForLua and CCCommonUtilsForLua.getPropByIdGroup then
            return CCCommonUtilsForLua:getPropByIdGroup(xmlName, key, "unlock_condition")
        end
        return ""
    end)
    if not ok or type(value) ~= "string" then
        return ""
    end
    value = string.gsub(value, "^%s+", "")
    value = string.gsub(value, "%s+$", "")
    return value
end

-- ============== 单例 ==============
function UnlockController.getInstance()
    if not _instance then
        _instance = setmetatable({
            _listeners = {},
            _unlocked_detail_cache = {},
        }, UnlockController)
    end
    return _instance
end

-- ============== 核心判定 ==============

--[[
    明细表散落路径：段内第一段为 UnlockConditionDetail 行 id，最后一段为阈值，中间为表达式参数。
    推荐：id,阈值 ；多条件用 ; 分隔（例 60087501,1;60087502,10）；带建筑等参数：60087501,423000,5
    仍兼容：含 | 的旧串（段内 ;）如 60087501;1|60087502;10

    入参：
      {
          feature_key = "...",              -- 可选；用于首次解锁缓存
          scatter_spec_detail = "...",      -- 也兼容 scatter_spec / unlock_conditions
          scatter_segments = {},            -- 可选；业务已解析好的 detail 条件数组
          ctx = ctx,                        -- 可选
          detail_db = db,                   -- 可选
          first_unlock_callback = fn,       -- 可选；payload.is_first_unlock
      }
    @return unlocked(bool), failedInfo_or_nil(table), detailResult(full), isFirstUnlock(bool)
]]
function UnlockController:checkWithDetail(opt)
    if type(opt) ~= "table" then
        local failed = {
            reason = "invalid_detail_check_options",
        }
        return false, failed, {
            unlocked = false,
            failed = failed,
            is_first_unlock = false,
        }, false
    end
    local featureKey = opt.feature_key
    local scatterSpecDetail = opt.scatter_spec_detail or opt.scatter_spec or opt.unlock_conditions
    local scatterSegments = opt.scatter_segments or opt.parsed_segments
    local ctx = opt.ctx
    local detailDb = opt.detail_db
    local firstUnlockCallback = opt.first_unlock_callback or opt.on_first_unlock or opt.callback
    local swOn = UnlockController.isUnlockConditionEnabled()
    UnlockTrace.print(
        "ctrl_detail_enter",
        "switch_on=" .. tostring(swOn),
        "feature_key=" .. tostring(featureKey or ""),
        "scatter=" .. tostring(scatterSpecDetail or "")
    )

    if not swOn then
        local spec = scatterSpecDetail
        if type(spec) ~= "string" then
            spec = ""
        end
        UnlockTrace.print("ctrl_detail_bypass", "switch_off", "passed=true", "scatter=" .. spec)
        local bypassFull = {
            unlocked = true,
            failed = nil,
            scatter_spec = spec,
            unlock_present_detail = nil,
            is_first_unlock = false,
        }
        if type(firstUnlockCallback) == "function" then
            pcall(firstUnlockCallback, {
                feature_key = featureKey,
                mode = "detail",
                passed = true,
                is_first_unlock = false,
                full = bypassFull,
            })
        end
        return true, nil, bypassFull, false
    end
    detailDb = detailDb or UnlockConditionDetailStore.getCfgData()
    local full = UnlockFeatureCheck.evaluate(scatterSpecDetail, ctx, detailDb, scatterSegments)
    if not full.unlocked then
        if featureKey then
            self._unlocked_detail_cache[tostring(featureKey)] = nil
        end
        local reason = full.failed and full.failed.reason or "unknown"
        UnlockTrace.print("ctrl_detail_done", "passed=false", "reason=" .. tostring(reason))
        full.is_first_unlock = false
        if type(firstUnlockCallback) == "function" then
            pcall(firstUnlockCallback, {
                feature_key = featureKey,
                mode = "detail",
                passed = false,
                failed = full.failed,
                is_first_unlock = false,
                full = full,
            })
        end
        return false, full.failed, full, false
    end
    local isFirstUnlock = false
    if featureKey then
        local k = tostring(featureKey)
        if not self._unlocked_detail_cache[k] then
            self._unlocked_detail_cache[k] = true
            isFirstUnlock = true
            UnlockTrace.print(
                "ctrl_emit_unlocked",
                "mode=detail",
                "feature_key=" .. tostring(featureKey),
                "present_detail_id=" .. tostring(full.unlock_present_detail and full.unlock_present_detail.id or "")
            )
            self:emit("unlock.unlocked", {
                feature_key = featureKey,
                mode = "detail",
                scatter_spec = scatterSpecDetail,
                unlock_present_detail = full.unlock_present_detail,
                is_first_unlock = true,
            })
            -- 批量模式自动收集首次解锁弹框条目
            if _batchEntries and full.unlock_present_detail then
                local row = full.unlock_present_detail
                if row.unlock_popup_pic or row.unlock_popup_title then
                    table.insert(_batchEntries, { detailRow = row, lookupId = row.id })
                end
            end
        end
    end
    full.is_first_unlock = isFirstUnlock
    if type(firstUnlockCallback) == "function" then
        pcall(firstUnlockCallback, {
            feature_key = featureKey,
            mode = "detail",
            passed = true,
            scatter_spec = scatterSpecDetail,
            unlock_present_detail = full.unlock_present_detail,
            is_first_unlock = isFirstUnlock,
            full = full,
        })
    end
    UnlockTrace.print(
        "ctrl_detail_done",
        "passed=true",
        "present_detail_id=" .. tostring(full.unlock_present_detail and full.unlock_present_detail.id or ""),
        "is_first_unlock=" .. tostring(isFirstUnlock)
    )
    return true, nil, full, isFirstUnlock
end

function UnlockController:purgeDetailUnlockCache(featureKey)
    if not featureKey then
        self._unlocked_detail_cache = {}
        return
    end
    self._unlocked_detail_cache[tostring(featureKey)] = nil
end

--- 按 feature_key 前缀清理明细「首次解锁」缓存（列传等批量弹链测试/重置）
function UnlockController:purgeDetailUnlockCacheByPrefix(prefix)
    if type(prefix) ~= "string" or prefix == "" then
        return
    end
    for k, _ in pairs(self._unlocked_detail_cache) do
        if type(k) == "string" and string.sub(k, 1, #prefix) == prefix then
            self._unlocked_detail_cache[k] = nil
        end
    end
end

--[[
    批量消费明细首次解锁：与 checkWithDetail 同判定与缓存规则，但不派发 unlock.unlocked（由调用方合并 UI）。
    @param items { { feature_key=string, scatter_spec=string, scatter_segments=table }, ... }
    @return { { feature_key=, scatter_spec=, unlock_present_detail=, full= }, ... }
]]
function UnlockController:pullBatchDetailFirstUnlocks(items, ctx, detailDb)
    local out = {}
    if not UnlockController.isUnlockConditionEnabled() then
        return out
    end
    detailDb = detailDb or UnlockConditionDetailStore
    for _, it in ipairs(items or {}) do
        local featureKey = it and it.feature_key
        local scatterSpecDetail = it and it.scatter_spec
        local scatterSegments = it and (it.scatter_segments or it.parsed_segments)
        if type(featureKey) == "string"
            and (
                (type(scatterSpecDetail) == "string" and scatterSpecDetail ~= "")
                or type(scatterSegments) == "table"
            )
        then
            local full = UnlockFeatureCheck.evaluate(scatterSpecDetail, ctx, detailDb, scatterSegments)
            if not full.unlocked then
                if featureKey then
                    self._unlocked_detail_cache[tostring(featureKey)] = nil
                end
            else
                local k = tostring(featureKey)
                if not self._unlocked_detail_cache[k] then
                    self._unlocked_detail_cache[k] = true
                    UnlockTrace.print(
                        "ctrl_batch_detail_unlock",
                        "feature_key=" .. tostring(featureKey),
                        "present_detail_id=" .. tostring(full.unlock_present_detail and full.unlock_present_detail.id or "")
                    )
                    table.insert(out, {
                        feature_key = featureKey,
                        scatter_spec = scatterSpecDetail,
                        unlock_present_detail = full.unlock_present_detail,
                        full = full,
                    })
                end
            end
        end
    end
    return out
end

-- ============== 事件机制 (Lua 内部模块解耦) ==============
function UnlockController:on(eventName, handler)
    if type(eventName) ~= "string" or type(handler) ~= "function" then
        return
    end
    self._listeners[eventName] = self._listeners[eventName] or {}
    table.insert(self._listeners[eventName], handler)
end

--- 移除此前 on 注册的同一函数引用（未找到则忽略）
function UnlockController:off(eventName, handler)
    if type(eventName) ~= "string" or type(handler) ~= "function" then
        return
    end
    local list = self._listeners[eventName]
    if not list then
        return
    end
    for i = #list, 1, -1 do
        if list[i] == handler then
            table.remove(list, i)
        end
    end
end

function UnlockController:emit(eventName, payload)
    local list = self._listeners[eventName]
    if not list then
        return
    end
    for _, handler in ipairs(list) do
        local ok, err = pcall(handler, payload)
        if not ok then
            print("[UnlockController] listener error:", eventName, err)
        end
    end
end

-- ============== C++ 调用入口 (事件方式) ==============
-- 约定:
--      C++ 通过 LuaController:call("_gOnUnlockEvent", dict) 调用
--      dict 字段:
--          name                ->  事件名, 当前支持 "unlock.check_detail"
--          feature_key         ->  逻辑功能 key
--          scatter_spec_detail ->  散落条件字符串 (如 "60087501,1;60087502,10")
--          callback_id         ->  可选, 异步回调 id (C++ 自定义)
--          ctx                 ->  可选, 上下文 table
--      C++ 监听返回事件:
--          name = "unlock.result_detail"
--          payload = { callback_id, feature_key, passed, failed, full, is_first_unlock }
function UnlockController:dispatch(eventName, dict)
    dict = dict or {}
    UnlockTrace.print("ctrl_dispatch", "event=" .. tostring(eventName), "feature_key=" .. tostring(dict.feature_key or ""))

    if eventName == "unlock.check_detail" then
        local passed, failed, full, isFirstUnlock =
            self:checkWithDetail({
                feature_key = dict.feature_key,
                scatter_spec_detail = dict.scatter_spec_detail or dict.unlock_conditions,
                scatter_segments = dict.scatter_segments or dict.parsed_segments,
                ctx = dict.ctx,
                detail_db = dict.detail_db,
                first_unlock_callback = dict.first_unlock_callback,
            })
        local payload = {
            callback_id = dict.callback_id,
            feature_key = dict.feature_key,
            passed = passed,
            failed = failed,
            full = full,
            is_first_unlock = isFirstUnlock,
        }
        self:emit("unlock.result_detail", payload)
        UnlockTrace.print(
            "ctrl_dispatch_result",
            "unlock.result_detail",
            "passed=" .. tostring(passed),
            "is_first_unlock=" .. tostring(isFirstUnlock)
        )
        return passed, failed
    end

    UnlockTrace.print("ctrl_dispatch_fail", "unsupported_event", tostring(eventName))
    return nil, { error = "unsupported_event", name = eventName }
end

-- ============== 通用表字段解锁判定 ==============
-- 特殊表解析器注册表: key=tableName, value=function(key)->scatter_string
-- 用于将非标准格式的表字段解析为 checkWithDetail 可用的散落串
local SPECIAL_TABLE_PARSERS = {}

--- 注册特殊表的自定义解析器
--- @param tableName string 表名
--- @param parser    function(key) -> string 解析函数，返回散落串
function UnlockController.registerTableParser(tableName, parser)
    SPECIAL_TABLE_PARSERS[tableName] = parser
end

--- 通用表字段解锁判定（供 C++ fireEventRef 调用）
--- 使用 checkWithDetail 解析明细 ID 格式散落条件
--- @param tableName string 配置表名 (如 "scienceType")
--- @param key       string|number 主键 id
--- @param fieldName string|nil 字段名，默认 "unlock_condition"
--- @return boolean 是否解锁（无配置时默认 true）
function UnlockController:checkTableFieldUnlock(tableName, key, fieldName)
    tableName = tostring(tableName or "")
    key = tostring(key or "")

    local condStr
    local parser = SPECIAL_TABLE_PARSERS[tableName]
    if parser then
        condStr = parser(key)
    else
        fieldName = fieldName or "unlock_condition"
        condStr = CCCommonUtilsForLua:call("getPropByIdGroup", tableName, key, fieldName)
    end

    if not condStr or condStr == "" then
        return true
    end

    local featureKey = tableName .. "_" .. key
    local passed, failed, full, isFirstUnlock = self:checkWithDetail({
        feature_key = featureKey,
        scatter_spec_detail = condStr,
    })

    return passed == true
end

-- ============== 批量解锁弹框会话 ==============
-- 批量会话收集容器: nil = 未在批量模式中
local _batchEntries = nil

--- 开始批量检查会话
function UnlockController:startBatchCheck()
    _batchEntries = {}
end

--- 结束批量检查会话，返回已构建的弹框 view（或 nil）
-- 调用方自行决定何时通过 PopupViewController:addPopupView(view) 展示
function UnlockController:finishBatchCheck()
    local entries = _batchEntries
    _batchEntries = nil
    if not entries or #entries == 0 then
        return nil
    end
    local UnlockPresenter = require("unlock_system.UnlockPresenter")
    return UnlockPresenter.buildCelebratePopupBatch(entries)
end

-- TODO: 后续可扩展 getTableFieldUnlockHint 方法，返回解锁提示 view 数据

-- ============== 全局函数 (供 C++ 直接 LuaController:call) ==============
function _gOnUnlockEvent(eventName, dict)
    UnlockTrace.print("cpp_g_on_unlock", "event=" .. tostring(eventName))
    return UnlockController.getInstance():dispatch(eventName, dict)
end

return UnlockController
