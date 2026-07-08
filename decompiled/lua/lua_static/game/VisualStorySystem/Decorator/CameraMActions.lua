--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       Camera 装饰器                                          *
 *                                     大地图相关镜头的脚本                                       *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local CameraMActions = class("CameraMActions")

--[[********************************************************************************************
 * moveC -- 镜头中心跳转到地图上的位置，以地图格子为单位                                               *
 *           配置param参数: x;y                                                                 *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function CameraMActions:moveC(config, callback)
    local p     = string.split(config.origin.param, "|")
    local scene = WorldMapView:call("instance")
    local point = decutils.convTileConfigToTile(p[1])

    if scene then
        scene:call("gotoTilePoint", point)
        callback(config)
    end
end

--[[********************************************************************************************
 * fadeC -- 屏幕渐显/渐隐                                                                        *
 *           配置param参数: 参数|进行的时间                                                        *
 *                         1：渐显，由黑变显示出来 (FadeOut)                                       *
 *                         2：渐隐，逐渐变黑 (FadeIn)                                             *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function CameraMActions:fadeC(config, callback)
    if self.layer == nil or tolua.isnull(self.layer) then 
        CCLoadSprite:call("doResourceByCommonIndex", 1, true)
        local winSize = cc.Director:sharedDirector():getIFWinSize()
        self.layer    = CCLoadSprite:call("createScale9Sprite", "black_frame.png")
        self.layer:setAnchorPoint( ccp(0,0) )
        self.layer:setContentSize( winSize )
    end
    
    if self.layer then 
        local uiLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX-1)
        if uiLayer then 
            uiLayer:addChild(self.layer)
            local params = string.split(config.origin.param, "|")
            local fade   = nil

            if params[1] == "2" then 
                self.layer:setOpacity(0)
                fade = cc.FadeIn:create( tonumber(params[2]) )
            end

            if params[1] == "1" then 
                self.layer:setOpacity(255)
                fade = cc.FadeOut:create( tonumber(params[2]) )
            end

            if fade then
                local cb = cc.CallFunc:create(function()
                    callback(config)
                end)
                local seq = cc.Sequence:create(fade, cb)
                self.layer:stopAllActions()
                self.layer:runAction(seq)
            end
        end
    end
end

--[[********************************************************************************************
 * shakeC -- 屏幕震屏，只震动内城地图，不震动ui                                                     *
 *           配置param参数: 振幅|持续时间                                                         *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function CameraMActions:shakeC(config, callback)
    local p     = string.split(config.origin.param, "|")
    local xy    = string.split(p[1], ";")
    local scene = WorldMapView:call("instance")

    if scene then
        local shake = CCShake:call("createWithStrength", tonumber(p[2]), tonumber(xy[1]), tonumber(xy[2]))
        local function finish() 
            callback(config)
        end
        local call = cc.CallFunc:create(finish)
        local sequence = cc.Sequence:create( shake, call)
        scene:runAction(sequence)
    end
end

return CameraMActions