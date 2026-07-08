--[[
    QuickEquipSetDataCmd_v2020
    一键切换 - 保存设置

    发送数据：
        index = 1
        data = {
            lord_equip_cli = {
                equips = {
                    "5451076b7c844ae58544e4097cc576da",
                    "8b161a7c53ea4d68b42344f54d9bfde3",
                    "867884f8d2994f91a41b37449ecd73f9",
                    "ea940322c77e4a79ab7bb04c7c441c09",
                }
            }
        }
]] 

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020").getInstance()

local QuickEquipSetDataCmd_v2020 = class("QuickEquipSetDataCmd_v2020", LuaCommandBase)

function QuickEquipSetDataCmd_v2020.create(index, data, callback)
    local cmd = QuickEquipSetDataCmd_v2020.new()
    cmd:initWithName("oneKeyLoad.set")
    cmd:putParam("index", CCInteger:create(index))
    cmd:putParam("data", data)
    cmd.callback = callback
    return cmd
end

function QuickEquipSetDataCmd_v2020:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        LuaController:flyHint("", "", getLang("115893"))    --115893=保存失败
        return params
    end

    if params.errorCauseCode then
        LuaController:flyHint("", "", getLang("115893"))    --115893=保存失败
        return params
    end

    if self.callback then
        self.callback()
    end

    QuickEquipmentController_v2020.getInstance().m_equipLackTbl = nil
    QuickEquipmentController_v2020.getInstance():getEquipLackTbl()
    CCSafeNotificationCenter:call("postNotification", "QuickEquipSetDataCmd_v2020:handleReceive")
    LuaController:flyHint("", "", getLang("115894"))    --115894=保存成功
    return true
end

return QuickEquipSetDataCmd_v2020