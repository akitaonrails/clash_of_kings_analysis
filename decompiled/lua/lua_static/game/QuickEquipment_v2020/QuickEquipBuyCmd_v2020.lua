--[[
    QuickEquipBuyCmd_v2020
    一键切换 - 购买栏位
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020").getInstance()

local QuickEquipBuyCmd_v2020 = class("QuickEquipBuyCmd_v2020", LuaCommandBase)

function QuickEquipBuyCmd_v2020.create(index)
    local cmd = QuickEquipBuyCmd_v2020.new()
    cmd:initWithName("oneKeyLoad.unlock")
    cmd:putParam("index", CCInteger:create(index))
    cmd.m_index = index
    return cmd
end

function QuickEquipBuyCmd_v2020:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    QuickEquipmentController_v2020.getInstance().m_equipLackTbl = nil
    QuickEquipmentController_v2020.getInstance():addNewSettingConfig(self.m_index)
    CCSafeNotificationCenter:call("postNotification", "QuickEquipmentMainView_v2020:initScrollView")
    if CCCommonUtilsForLua:isFunOpenByKey("QuickSwitchEquipmentLayer_v2021") then
        CCSafeNotificationCenter:postNotification("QuickSwitchEquipmentLayer_v2021:updateView")
    end
    return true
end

return QuickEquipBuyCmd_v2020
