--[[********************************************************************************************
 ***                                   COK - 可视化剧情系统                                    ***
 ***********************************************************************************************
 *                                                                                             *
 *                                       Effect 装饰器                                          *
 *                                      主城相关npc脚本                                          *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local NPCCActions = class("NPCCActions")

--[[********************************************************************************************
 * createPC -- 创建npc在像素上                                                                   *
 *           配置param参数: id|坐标|朝向|缩放比例                                                  *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function NPCCActions:createPC(config, callback)
    local params  = string.split( config.origin.param , "|" )
    local layer   = ImperialScene:call("getInstance"):getChildByName("m_touchLayer"):getChildByName("m_mainCityCarNode")
    local point   = decutils.convPixelPointConfig(params[2])

    local xmlData = luaXmlController:getGroupByKey( "luaxml_script_npc" )
    local npcData = xmlData[ params[1] ]

    if npcData and (self.ani == nil or tolua.isnull(self.ani)) then 
        self.aniType = npcData.type
        self.ani = decutils.createAnim(npcData)
    end

    self.ani:setPosition( point               )
    self.ani:setScale(    tonumber(params[4]) )
    layer:addChild(       self.ani            )

    if self.aniType == '2' and npcData.flip == "1" then 
        self.ani:setScaleX( tonumber(params[4]) * -1 )
    end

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
function NPCCActions:setVisibleC(config, callback)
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
function NPCCActions:movePC(config, callback)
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
 * playAnimC -- 播放人物动画                                                                     *
 *           配置param参数: animName|loop|loopNum                                               *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function NPCCActions:playAnimC(config, callback)
    if self.ani ~= nil and not tolua.isnull(self.ani) then 
        local params = string.split( config.origin.param , "|" )
        if self.aniType == '1' then
            self.ani:setAnimation( tonumber(params[3]), params[1], params[2]=="1" )
        elseif self.aniType == '2' then
            -- self.ani:getAnimationObj():setToSetupPose()
            -- self.ani:getAnimationObj():setAnimation( tonumber(params[3]), params[1], params[2]=="1" )
        end
    end

    callback( config )
end

--[[********************************************************************************************
 * stopAnimC -- 停止播放动画                                                                     *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
-- function NPCCActions:stopAnimC(config, callback)
--     if self.ani ~= nil and not tolua.isnull(self.ani) then 
--         self.ani:getAnimationObj():setToSetupPose()
--     end

--     callback( config )
-- end

--[[********************************************************************************************
 * setDirC -- 设置人物朝向                                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function NPCCActions:setDirC(config, callback)
    if self.ani ~= nil and not tolua.isnull(self.ani) then 
        if self.aniType == '1' then
            self.ani:setAnimation(0, "walk_"..config.origin.param, true)
        elseif self.aniType == '2' then
            -- self.ani:getAnimationObj():setAnimation(0, "walk_"..config.origin.param, true)
        end
    end

    callback( config )
end

--[[********************************************************************************************
 * deleteC -- 删除建立的特效                                                                     *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                               *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function NPCCActions:deleteC(config, callback)
     
    if self.ani ~= nil and not tolua.isnull(self.ani) then 
        if self.ani:getParent() then 
            self.ani:removeFromParent()
            self.ani = nil
        end
    end

    callback( config )
end

--[[********************************************************************************************
 * addBubble -- 添加气泡                                                                     *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置          buttle|x|y|time
                                                      *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function NPCCActions:addBubbleC(config, callback)
    
    if self.ani ~= nil and not tolua.isnull(self.ani) then --这里是测试代码
         Dprint("addBubbleC", config.origin.param)
       
        local params  = string.split( config.origin.param , "|" )
        local xmlData = luaXmlController:getGroupByKey( "luaxml_script_bubble" )
        local bubbleData = xmlData[ params[1] ]
         
        local x = tonumber(params[2])
        local y = tonumber(params[3])
        local time =  params[4] and  params[4]~= "" and tonumber(params[4]) or 0
        local rootNode =   decutils.createBubble(bubbleData,time)

        rootNode:setPosition(ccp(x,y))
        self.ani:addChild(rootNode)
    end 
   

     callback( config )
end

--[[********************************************************************************************
 * deleteBubbleC -- 删除气泡                                                                     *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       config:   当前播放的剧情配置                                                             *
 *       callback: 完成后的回调                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function NPCCActions:deleteBubbleC(config, callback)
     Dprint("deleteBubbleC", config.origin.param)
    callback( config )
end
return NPCCActions