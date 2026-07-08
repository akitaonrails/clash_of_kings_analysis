--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       Effect 装饰器                                          *
 *                                         主城相关特效                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local EffectCActions = class("EffectCActions")

--[[********************************************************************************************
 * createC -- 创建特效                                                                          *
 *           配置param参数: luaxml_script_effect表id|像素位置|缩放比例                             *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function EffectCActions:createPC(config, callback)
    local params  = string.split( config.origin.param , "|" )
    local layer   = ImperialScene:call("getInstance"):getChildByName("m_touchLayer"):getChildByName("m_mainCityCarNode") 
    local point   = decutils.convPixelPointConfig(params[2])

    local xmlData = luaXmlController:getGroupByKey( "luaxml_script_effect" )
    local effData = xmlData[ params[1] ]

    if effData and (self.ani == nil or tolua.isnull(self.ani)) then 
        self.aniType = effData.type
        self.ani = decutils.createAnim(effData)
    end

    self.ani:setPosition( point               )
    self.ani:setScale(    tonumber(params[3]) )
    layer:addChild(       self.ani            )

    callback( config )
end

--[[********************************************************************************************
 * setVisibleC -- 显示/隐藏特效                                                                  *
 *           配置param参数: 1：显示  2：隐藏                                                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function EffectCActions:setVisibleC(config, callback)
    if self.ani ~= nil and not tolua.isnull(self.ani) then 
        self.ani:setVisible( config.origin.param == "1" )
    end

    callback( config )
end

--[[********************************************************************************************
 * movePC -- 让特效在地图上移动，以像素为单位                                                       *
 *           配置param参数: x;y|time                                                            *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function EffectCActions:movePC(config, callback)
    if self.ani ~= nil and not tolua.isnull(self.ani) then 
        local params   = string.split( config.origin.param , "|" )
        local point    = decutils.convPixelPointConfig(params[1])
        local moveto   = cc.MoveTo:create(   tonumber(params[2]), point )

        local cb = cc.CallFunc:create(function()
            callback(config)
        end)
		local sequence = cc.Sequence:create( moveto, cb )
		self.ani:runAction(sequence)
    end
end

--[[********************************************************************************************
 * deleteC -- 删除建立的特效                                                                     *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function EffectCActions:deleteC(config, callback)
    if self.ani ~= nil and not tolua.isnull(self.ani) then 
        if self.ani:getParent() then 
            self.ani:removeFromParent()
            self.ani = nil
        end
    end

    callback( config )
end

return EffectCActions