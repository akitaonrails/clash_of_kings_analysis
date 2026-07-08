--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                      房间类型点击句柄 工厂                                     *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local RoomHandlerFactory = class("RoomHandlerFactory")

--[[********************************************************************************************
 * createHandlerWithConfig -- 根据配置文件创建对应类型的 handler                                   *
 *                                                                                             *
 *=============================================================================================]]
function RoomHandlerFactory:createHandlerWithConfig(config)
    if config == nil then return nil end
    if config.room_module == "1" then 
        return Drequire("game.ArkhamFactory.RoomHandler.FacilityRoomHandler").new(config)
    end
    if config.room_module == "2" then 
        return Drequire("game.ArkhamFactory.RoomHandler.RewardRoomHandler").new(config)
    end
    if config.room_module == "3" then 
        return Drequire("game.ArkhamFactory.RoomHandler.JumpRoomHandler").new(config)
    end
end

return RoomHandlerFactory