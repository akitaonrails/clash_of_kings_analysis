--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       房间上锁模块工厂                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local RoomLockModuleFactory = class("RoomLockModuleFactory")

--[[********************************************************************************************
 * createLockModuleWithConfig -- 根据配置文件创建对应类型的 解锁模块                                 *
 *                                                                                             *
 *=============================================================================================]]
function RoomLockModuleFactory:createLockModuleWithConfig(config)
    if config == nil then return nil end
    if config.lock_module == "0" then
        return Drequire("game.ArkhamFactory.RoomLockModule.DontNeedLockModule").new(config)
    end
    if config.lock_module == "1" then
        return Drequire("game.ArkhamFactory.RoomLockModule.GoodsLockModule").new(config)
    end
    if config.lock_module == "2" then
        return Drequire("game.ArkhamFactory.RoomLockModule.BattleLockModule").new(config)
    end
    if config.lock_module == "3" then
        return Drequire("game.ArkhamFactory.RoomLockModule.LimitLockModule").new(config)
    end
    if config.lock_module == "4" then
        return Drequire("game.ArkhamFactory.RoomLockModule.NoPlanLockModule").new(config)
    end
    if config.lock_module == "5" then
        return Drequire("game.ArkhamFactory.RoomLockModule.GoodsNoConsumeLockModule").new(config)
    end
end

return RoomLockModuleFactory