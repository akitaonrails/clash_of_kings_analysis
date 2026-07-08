local ActivityPageListIcon = class("ActivityPageListIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function ActivityPageListIcon.create(nodeSize, contentSize)
	local view = ActivityPageListIcon.new(nodeSize) --get Node
	view.m_controlType = 1
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end

	return false
end

function ActivityPageListIcon:initView(nodeSize, contentSize)  --view初始化函数
	self:setContentSize(nodeSize)
	self.nodeSize = nodeSize
	self:setVisible(false)  --设置刷新页面为false
	self:makeRedDot()
 	self:getDataInfo()
	return true
end

function ActivityPageListIcon:onDotChange( red_tbl )
	if red_tbl.redDotGroup == require("game.RedDotMgr.KpiActRedDotMgr").getInstance(self.m_controlType):getRedDotGroup() then

		local total_count = red_tbl.totalCount
		if self.m_redDotNode then
			self.m_redDotNode:setVisible(total_count > 0)
			self.m_redDotLabel:setString(tostring(total_count))
		end
	end
end

function ActivityPageListIcon:onEnter( )
	registerScriptObserver(self, self.getDataInfo, MSG_REPAY_INFO_INIT) --对象，对象的方法，事件
	registerScriptObserver(self, self.getDataInfo, "msg.activity.init")
	registerScriptObserver(self, self.getDataInfo, "CheckFunIconOpen")
	registerScriptObserver(self, self.touchEvent, "MSG_show_activity_page_view")
	require("game.RedDotMgr.KpiActRedDotMgr").getInstance(self.m_controlType):getRedDotChangeEvent():add(self.onDotChange,self)
	registerScriptObserver(self, self.refreshRedDotCount, MSG_TOOL_CHANGE)
	registerScriptObserver(self, self.refreshRedDotCount, "msg_tool_init_end")	
end

function ActivityPageListIcon:onExit( )
	unregisterScriptObserver(self, MSG_REPAY_INFO_INIT)
	unregisterScriptObserver(self, "msg.activity.init")
	unregisterScriptObserver(self, "CheckFunIconOpen")
	unregisterScriptObserver(self, "MSG_show_activity_page_view")
	require("game.RedDotMgr.KpiActRedDotMgr").getInstance(self.m_controlType):getRedDotChangeEvent():remove(self.onDotChange,self)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
	unregisterScriptObserver(self, "msg_tool_init_end")	
end

function ActivityPageListIcon:refreshRedDotCount()
	local activityCtrlIns = ActivityController.getInstance()
	local pageIds = activityCtrlIns:getSortedActivityPageIds(self.m_controlType)
	local call_ids = activityCtrlIns:convertPageId2CallId(pageIds)
	for _,v in ipairs(call_ids) do
		local mgrIns = activityCtrlIns:accessActMgrIns(v)
        if mgrIns and mgrIns.refreshRedDotCount then
            mgrIns:refreshRedDotCount()
        end
	end
end

function ActivityPageListIcon:touchEvent()
    if CCCommonUtilsForLua:isFunOpenByKey("KPICenter") then
    	cclog("ActivityPageListIcon:touchEvent")
    	
    	require("game.kpiCenter.kpiCenterController").showMainView()
    else
	    local pageIds = ActivityController.getInstance():getSortedActivityPageIds(self.m_controlType)
	    if not table.isNilOrEmpty(pageIds) and #pageIds > 1 then
	        local lua_path = "game.activity.ActivityPage.ActivityPageView"
	        local view = Drequire(lua_path):create(nil,self.m_controlType)
	        PopupViewController:addPopupInView(view)
	    else
	    	if self.activityPanel then
		        -- self.activityPanel:call("onTouchFunc")
		        self.activityPanel:onTouchFunc()
		    end
	    end
		LogController:sendUserBehaviorEvent("right", 1, "payActivity")
	end
end

function ActivityPageListIcon:getDataInfo()
	-- self:removeAllChildren()
	if self:getChildByTag(121) then
		self:removeChildByTag(121)
	end
    self:setVisible(false)
    self.activityPanel = nil
	-- 跨服不显示
	local isCross = isCrossServerNow()
	if FunOpenController:isOpen(FUN_ICON_UI_Active) and not isCross then
		local activityCtrlIns = ActivityController.getInstance()
        local pageIds = activityCtrlIns:getSortedActivityPageIds(self.m_controlType)
        if not table.isNilOrEmpty(pageIds) and #pageIds > 0 then
            local p_a = pageIds
            activityCtrlIns:checkAndPrepareDyRes(p_a)
            local call_ids = activityCtrlIns:convertPageId2CallId(pageIds)
            require("game.RedDotMgr.KpiActRedDotMgr").getInstance(self.m_controlType):checkActHasRedDots(call_ids)

            
            -- /Users/mac/Documents/my_projects/cok/client/IF/Resources/lua_static/game/UIComponent/ActivityBox_v2.lua
            local activityPanel = Drequire("game.UIComponent.ActivityBox_v2").create(self.m_controlType)
            -- ActivityBox_v2:call("create")
            if activityPanel then
                self:addChild(activityPanel)
                activityPanel:setTag(121)
                activityPanel:setPosition(cc.p(self.nodeSize.width*0.5, 0))
                -- activityPanel:setTag(999)
                self.activityPanel = activityPanel
                self:setVisible(true)
            end
        end
    end
end

function ActivityPageListIcon:makeRedDot(  )
	if self.m_redDotNode then
		return
	end

	self.m_redDotNode = cc.Node:create()
	self.m_redDotNode:setPosition(cc.p(72, 65))
	self:addChild(self.m_redDotNode, 1)

	local redDotSprite = CCLoadSprite:call("createSprite", "mail_unread_Icon.png")
	redDotSprite:setScale(0.5)
	self.m_redDotNode:addChild(redDotSprite)

	self.m_redDotLabel = cc.Label:createWithSystemFont("", "Helvetica", 14, cc.size(0, 0))
	self.m_redDotNode:addChild(self.m_redDotLabel)

	self.m_redDotNode:setVisible(false)
end

return ActivityPageListIcon
