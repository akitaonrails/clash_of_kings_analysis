--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       Camera 装饰器                                          *
 *                                      主城相关镜头的脚本                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local CameraCActions = class("CameraCActions")

--[[********************************************************************************************
 * movePC -- 镜头中心跳转到地图上的位置，以像素为单位                                                 *
 *           配置param参数: x;y|进行的时间                                                        *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function CameraCActions:movePC(config, callback)
    local p     = string.split(config.origin.param, "|")
    local scene = ImperialScene:call("getInstance")
    local point = decutils.convPixelPointConfig(p[1])

    if scene then
        scene:call("onMoveToPos", point.x, point.y, 2, tonumber(p[2]), 2, true)
        local entryId
        entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) 
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entryId)
            callback(config)
        end, tonumber(p[2]), false)
    end
end

--[[********************************************************************************************
 * buildC -- 镜头中心跳转到指定建筑的位置                                                           *
 *           配置param参数: buildID|进行的时间                                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function CameraCActions:buildC(config, callback)
    local p     = string.split(config.origin.param, "|")
    local scene = ImperialScene:call("getInstance")

    if scene then
        if  tonumber(p[1]) == 9990500 then --这里要裂开了
            scene:call("onMoveToNodeAndPlay",tonumber(p[1]),false,false)
        else 
            if p[2] and tonumber(p[2]) == 1 then
                scene:call("onMoveToSpeBuildAndPlay", tonumber(p[1]),false,false)
            else 
                scene:call("onMoveToBuild",tonumber(p[1]))
            end 
        end 
        local entryId
        entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) 
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entryId)
            callback(config)
        end, 1, false)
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
function CameraCActions:fadeC(config, callback)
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
function CameraCActions:shakeC(config, callback)
    local p     = string.split(config.origin.param, "|")
    local xy    = string.split(p[1], ";")
    local scene = ImperialScene:call("getInstance")

    if scene then
        local shake = CCShake:call("createWithStrength", tonumber(p[2]), tonumber(xy[1]), tonumber(xy[2]))
        local function finish() 
            callback(config)
        end
        local call     = cc.CallFunc:create(finish)
        local sequence = cc.Sequence:create( shake, call)
        scene:runAction(sequence)
    end
end

return CameraCActions