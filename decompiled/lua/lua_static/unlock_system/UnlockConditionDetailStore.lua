-- @File:   UnlockConditionDetailStore.lua
-- @Desc:   运行时从策划表 luaxml_unlock_condition_detail 读取明细行
--          一行 = 条件映射 + 锁定/庆贺表现；配置由策划维护，不在代码里写死

local UnlockTrace = require("unlock_system.UnlockTrace")

local UnlockConditionDetailStore = {}

local GROUP = "luaxml_unlock_condition_detail"

local _rowCache = {}
local _xmlCtrl = nil

local function getLuaXmlController()
    if _xmlCtrl then
        return _xmlCtrl
    end
    _xmlCtrl = luaXmlController:getGroupByKey(GROUP)
    return _xmlCtrl
end

local function normalizeRow(detailId, rowDict)
    if type(rowDict) ~= "table" or next(rowDict) == nil then
        return nil
    end

    local row = { id = detailId }
    for field, value in pairs(rowDict) do
        if value ~= nil and tostring(value) ~= "" then
            row[field] = tostring(value)
        end
    end
    if tostring(row.id or "") == "" then
        row.id = detailId
    end

    if tostring(row.condition_id or "") == "" then
        return nil
    end
    return row
end

function UnlockConditionDetailStore.getCfgData()
    local xml = getLuaXmlController()
    if not xml then
        UnlockTrace.print("detail_store_miss", "detail_id=" .. detailId, "reason=no_luaXmlController")
        return nil
    end
    return xml
end

function UnlockConditionDetailStore.getRowDataById(detailId)
    detailId = tostring(detailId or "")
    if detailId == "" then
        return nil
    end

    local xml = getLuaXmlController()
    if not xml then
        UnlockTrace.print("detail_store_miss", "detail_id=" .. detailId, "reason=no_luaXmlController")
        return nil
    end
    local rowData = xml[detailId]
    if not rowData then
        UnlockTrace.print("detail_store_miss", "detail_id=" .. detailId, "group=" .. GROUP)
        return nil
    end
    return rowData
end

function UnlockConditionDetailStore.purgeCache()
    _rowCache = {}
end

setmetatable(UnlockConditionDetailStore, {
    __index = function(_, detailId)
        return UnlockConditionDetailStore.getRowDataById(detailId)
    end,
})

return UnlockConditionDetailStore
