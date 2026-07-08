
--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                      EffectUI 装饰器                                          *
 *                                      大地图相关特效添加                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local EffectUIActions = class("EffectUIActions")

--[[********************************************************************************************
 * createC -- 创建特效                                                                          *
 *           配置param参数: luaxml_script_effect表id|像素百分比位置|缩放比例|特效的层级(默认为1)       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function EffectUIActions:createPC(config, callback)
    local params  = string.split( config.origin.param , "|" )
    local layerM  = 1
    if params[4] ~= nil then 
        layerM = tonumber(params[4])
    end
    local layer   = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX-layerM)
    local point   = decutils.convPercentagePointConfig(params[2])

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
 * createAC -- 创建特效                                                                          *
 *           配置param参数: luaxml_script_effect表id|位置|缩放比例|特效的层级(默认为1)               *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
 function EffectUIActions:createAC(config, callback)
    local params  = string.split( config.origin.param , "|" )
    local layerM  = 1
    if params[4] ~= nil then 
        layerM = tonumber(params[4])
    end
    local layer   = SceneController:call("getCurrentLayerByLevel", LEVEL_MAX-layerM)
    local point   = decutils.convPointByConfig(params[2])

    local xmlData = luaXmlController:getGroupByKey( "luaxml_script_effect" )
    local effData = xmlData[ params[1] ]

    if effData and (self.ani == nil or tolua.isnull(self.ani)) then 
        self.aniType = effData.type
        self.ani = decutils.createAnim(effData)
    end

    self.ani:setPosition( point               )
    self.ani:setScale(    tonumber(params[3]) )
    if getIsLowView() then
        local scaleNum = cc.Director:getInstance():getIFWinSize().height / 1136
        layer:setScale(scaleNum)
        layer:setAnchorPoint(ccp(0.5, 0))
    end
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
function EffectUIActions:setVisibleC(config, callback)
    if self.ani ~= nil and not tolua.isnull(self.ani) then 
        self.ani:setVisible( config.origin.param == "1" )
    end

    callback( config )
end

--[[********************************************************************************************
 * movePC -- 让特效在地图上移动，以像素为单位                                                       *
 *           配置param参数: x百分比;y百分比|time                                                  *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function EffectUIActions:movePC(config, callback)
    if self.ani ~= nil and not tolua.isnull(self.ani) then 
        local params   = string.split( config.origin.param , "|" )
        local point    = decutils.convPercentagePointConfig(params[1])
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
function EffectUIActions:deleteC(config, callback)
    if self.ani ~= nil and not tolua.isnull(self.ani) then 
        if self.ani:getParent() then 
            self.ani:removeFromParent()
            self.ani = nil
        end
    end

    callback( config )
end

return EffectUIActions