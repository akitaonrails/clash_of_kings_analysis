--[[
    EquipmentSmeltCommand
    装备熔炼协议

    newEquipment.smelt
    传递参数
        type(int):   1： 装备熔炼  2 ： 材料熔炼
        smeltInfo
        [
            {
                itemid(String)  熔炼装备就是装备的uuid  熔炼材料就是材料的itemId
                num(int)  数量
            },

            {
                itemid(String)  熔炼装备就是装备的uuid  熔炼材料就是材料的itemId
                num(int)  数量
            },
        ]

    返回值
        smeltResult
        [
            {
                itemid(String)  itemId
                num(int)  数量
            },
            {
                itemid(String)  itemId
                num(int)  数量
            },
        ]
]]

local EquipmentSmeltCommand = class("EquipmentSmeltCommand", LuaCommandBase)

function EquipmentSmeltCommand.create(type, paramArr)
    local ret = EquipmentSmeltCommand.new()
    ret:initWithName("newEquipment.smelt")
    ret:putParam("type", CCInteger:create(type))
    ret:putParam("smeltInfo", paramArr)
    return ret
end

function EquipmentSmeltCommand:handleReceive(dict)
    local tbl, param_dict = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if tbl.infoDic.type == 1 then
        local smeltInfo = tbl.infoDic.smeltInfo
        for index, info in ipairs(smeltInfo) do
            EquipmentController:call("deleteMyEquipment", info.itemid)
        end
    elseif  tbl.infoDic.type == 2 then
        local smeltInfo = tbl.infoDic.smeltInfo
        for index, value in ipairs(smeltInfo) do
            local tinfo = ToolController:call("getToolInfoForLua", tonumber(value.itemId))
            if tinfo then
                local newCount = tinfo:call("getCNT") - value.num
                tinfo:call("setCNT", newCount > 0 and newCount or 0)
            end
        end
    end

    for index, resultData in ipairs(tbl.smeltResult) do
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(resultData.itemId))
        if tinfo then
            local newCount = tinfo:call("getCNT") + atoi(resultData.num)
            tinfo:call("setCNT", newCount)
        end
    end

    CCSafeNotificationCenter:postNotification("EquipmentSmeltView:showSmeltResult", param_dict)
    return true
end

return EquipmentSmeltCommand