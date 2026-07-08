--[[
    QuickEquipGetDataCmd_v2020
    一键切换 - 保存设置

    返回数据：
        loadData = {
            {
                index = 1,
                isUsed = 0,
                comment = "",
                subData = {
                    lord_equip = {
                        equips = {
                            "5451076b7c844ae58544e4097cc576da",
                            "8b161a7c53ea4d68b42344f54d9bfde3",
                            "867884f8d2994f91a41b37449ecd73f9",
                            "ea940322c77e4a79ab7bb04c7c441c09",
                        }
                    }
                },
            },
            ...
        }
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020").getInstance()

local QuickEquipGetDataCmd_v2020 = class("QuickEquipGetDataCmd_v2020", LuaCommandBase)

function QuickEquipGetDataCmd_v2020.create()
    local cmd = QuickEquipGetDataCmd_v2020.new()
    cmd:initWithName("oneKeyLoad.data")

	return cmd
end

function QuickEquipGetDataCmd_v2020:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    QuickEquipmentController_v2020.getInstance().m_equipLackTbl = nil
    QuickEquipmentController_v2020.getInstance():getInfoListBack(params)
	return true
end

return QuickEquipGetDataCmd_v2020