--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                    跳转 房间类型点击句柄                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local JumpRoomHandler = class("JumpRoomHandler")

--[[********************************************************************************************
 * ctor -- 构造函数                                                                             *
 *                                                                                             *
 *=============================================================================================]]
function JumpRoomHandler:ctor(config)
    self.config = config
end

--[[********************************************************************************************
 * doAction -- handler执行逻辑                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function JumpRoomHandler:doAction(lock)

    local room_para = string.split(self.config.room_para,";")
    local condStr = luaXmlController:getPropByIdGroup("luaxml_arkham_area",  tostring(room_para[1]), "unlock_condition")

    if condStr and condStr ~= "" then 
        local UnlockController = require("unlock_system.UnlockController")
        local passed = UnlockController.getInstance():checkWithDetail({
        feature_key = "arkham_area_" .. tostring(areaId),
        scatter_spec_detail = condStr,
        })

        if not passed then
            local name =   luaXmlController:getPropByIdGroup("luaxml_arkham_area",  tostring(room_para[1]), "area_name")
             CCCommonUtilsForLua:call("flyHint", "", "", getLang("624886",getLang(name)))
            return
        end
    end
    if lock then 
        ArkhamFactoryController:enterRoom(self.config.id)
        return
    end

    ArkhamFactoryController:enterRoomMap(room_para[1], room_para[2])
end

return JumpRoomHandler