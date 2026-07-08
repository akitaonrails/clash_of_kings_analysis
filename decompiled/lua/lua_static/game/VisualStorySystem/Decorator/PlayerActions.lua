--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       Player 装饰器                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local PlayerActions = class("PlayerActions")

--[[********************************************************************************************
 * controlC -- 执行玩家控制操作权切换                                                              *
 *            如配置为1，则玩家获得操作权，可自由操作                                                *
 *            如配置为2，则玩家丧失操作权，在界面最上方放置透明layer，拦截所有操作                       *
 *            该操作为及时模式，操作完成后，立刻执行下一步操作                                         *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function PlayerActions:controlC(config, callback)
    if config.origin.param == "1" then --玩家获得操控权
        if self.touchLayer ~= nil and not tolua.isnull(self.touchLayer) then 
            if self.touchLayer:getParent() then 
                self.touchLayer:removeFromParent()
            end
        end
    end

    if config.origin.param == "2" then --玩家丧失操控权
        if self.touchLayer == nil or tolua.isnull(self.touchLayer) then 
            local winSize = cc.Director:sharedDirector():getIFWinSize()
            self.touchLayer = cc.LayerColor:create(cc.c4b(0xff, 0x00, 0x00, 0x00), winSize.width, winSize.height)
            local function touchHandle( eventType, x, y )
                if eventType == "began" then
                    return true
                end
            end
            self.touchLayer:registerScriptTouchHandler(touchHandle)
            self.touchLayer:setTouchEnabled(true)
            self.touchLayer:setSwallowsTouches(true)
        end

        local uiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX-1)
        if uiLayer then 
            uiLayer:addChild(self.touchLayer)
        end
    end

    callback( config )
end

--[[********************************************************************************************
 * goToCityC -- 切换到内城                                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   无                                                                          *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function PlayerActions:goToCityC(config, callback)
    SceneController:call("gotoScene", SCENE_ID_MAIN)
    callback( config )
end

--[[********************************************************************************************
 * goToMapC -- 切换到外城大地图                                                                  *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   无                                                                          *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function PlayerActions:goToMapC(config, callback)
    SceneController:call("gotoScene", SCENE_ID_WORLD)
    callback( config )
end

return PlayerActions