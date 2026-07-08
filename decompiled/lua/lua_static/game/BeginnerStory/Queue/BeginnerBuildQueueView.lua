--[[********************************************************************************************
 ***                                      COK - 新手村                                        ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           行军队列                                            *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BeginnerBuildQueueView = class("BeginnerBuildQueueView", cc.Layer)

--[[********************************************************************************************
 * create -- 创建一个行军队列                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerBuildQueueView.create(iconSize, contentSize)
	local view = BeginnerBuildQueueView.new()
    Drequire("game.BeginnerStory.Queue.BeginnerBuildQueueView_ui"):create(view)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

--[[********************************************************************************************
 * initView -- 初始化视图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerBuildQueueView:initView(iconSize, contentSize)
    if not BeginnerStoryMgr:isInBeginnerStory() then 
        return false
    end

    self:setPositionY(-260)

    self:setVisible(false)
    registerScriptObserver(self, self.refresh, "Msg_Refresh_NewGuide_Queue")
    registerScriptObserver(self, self.refreshRally, "Msg_Refresh_NewGuide_Queue_rally")
    return true
end

--[[********************************************************************************************
 * refreshRally -- 集结特殊处理，显示内容和时间计算方式不一样                                         *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerBuildQueueView:refreshRally()
    self:setVisible(true)
    self.ui.m_icon:addChild(CCLoadSprite:call("createSprite", "march_icon.png"))
    self.ui.m_nameLabel:setString(getLang("115130", "3/3"))

    local timeConfig = BeginnerStoryMgr:getDataConfigByType("mass")[1]
    self.leftTime = tonumber(timeConfig.Mass_time) + tonumber(timeConfig.Attack_time)

    self.ui.m_timeLabel:setString( CC_SECTOA(self.leftTime) )
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

--[[********************************************************************************************
 * refresh -- 刷新                                                                              *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerBuildQueueView:refresh()
    if BeginnerStoryMgr.queue == nil then 
        self:setVisible(false)
        return
    end
    self:setVisible(true)
    dump(BeginnerStoryMgr.queue)
    self.ui.m_icon:addChild(CCLoadSprite:call("createSprite", "march_icon.png"))
    self.ui.m_nameLabel:setString(getLang("108740", BeginnerStoryMgr.queue.x, BeginnerStoryMgr.queue.y))
    self.leftTime = BeginnerStoryMgr.queue.leftTime
    self.ui.m_timeLabel:setString( CC_SECTOA(self.leftTime) )
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

--[[********************************************************************************************
 * updateTime -- 行军时间倒计时                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerBuildQueueView:updateTime()
    if self.leftTime > 0 then 
        self.leftTime = self.leftTime - 1
        self.ui.m_timeLabel:setString( CC_SECTOA(self.leftTime) )
    else
        BeginnerStoryMgr.queue = nil
        self:setVisible(false)
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
        end
    end
end

--[[********************************************************************************************
 * onSceneChanged -- 仅在大地图场景显示                                                           *
 *                                                                                             *
 *=============================================================================================]]
function BeginnerBuildQueueView:onSceneChanged(sceneId)
    local rel = (sceneId == SCENE_ID_WORLD) and BeginnerStoryMgr:isInBeginnerStory() and BeginnerStoryMgr.queue ~= nil
    
    self:setVisible(rel)
    if not rel then 
        BeginnerStoryMgr.queue = nil
        self:setVisible(false)
        if self.entry then
            unscheduleLuaScriptFunc(self.entry)
            self.entry = nil
        end
    end
end

function BeginnerBuildQueueView:onExit()
    unregisterScriptObserver(self, "Msg_Refresh_NewGuide_Queue")
end

return BeginnerBuildQueueView