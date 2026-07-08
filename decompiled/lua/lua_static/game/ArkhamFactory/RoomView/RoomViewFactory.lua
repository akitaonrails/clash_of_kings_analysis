--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        房间视图工厂                                           *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local RoomViewFactory = class("RoomViewFactory")

--[[********************************************************************************************
 * createView -- 根据配置信息创建对应房间视图                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config : 对应房间配置                                                                   *
 *       data   : 房间服务器数据                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function RoomViewFactory:createView(config, netData)
    if config == nil then return nil end
    CCLoadSprite:call("loadDynamicResourceByName", "ArkhamFactory_face")
    local view = nil
    if config.room_module == "1" then 
        view = Drequire("game.ArkhamFactory.RoomView.FacilityRoomView"):create(config, netData)
    end
    if config.room_module == "2" then 
        view = Drequire("game.ArkhamFactory.RoomView.RewardRoomView"):create(config, netData)
    end
    --类型3为 跳转类型，它自身没有任何界面，但在未解锁的情况下，需要一个解锁界面
    --如果 跳转类型房间已经被解锁，则不会运行到此逻辑，总结从房间节点处执行跳转操作
    --参考 JumpRoomHandler 的 do 函数逻辑
    if config.room_module == "3" then 
        view = Drequire("game.ArkhamFactory.RoomView.JumpLockRoomView"):create(config, netData)
    end
    if view ~= nil then 
        PopupViewController:addPopupView(view)
    end
end

return RoomViewFactory