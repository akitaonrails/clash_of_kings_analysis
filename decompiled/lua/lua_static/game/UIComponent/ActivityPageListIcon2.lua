
local superClass = require("game.UIComponent.ActivityPageListIcon")
local ActivityPageListIcon2 = class("ActivityPageListIcon2", superClass)

function ActivityPageListIcon2.create(nodeSize, contentSize)
	local view = ActivityPageListIcon2.new(nodeSize) --get Node
	view.touchEvent = ActivityPageListIcon2.touchEvent
	view.getDataInfo = ActivityPageListIcon2.getDataInfo
	view.m_controlType = 2
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end

	return false
end

function ActivityPageListIcon2:touchEvent()
    local pageIds = ActivityController.getInstance():getSortedActivityPageIds(self.m_controlType)
    if not table.isNilOrEmpty(pageIds) and #pageIds > 1 then
        local lua_path = "game.activity.ActivityPage.ActivityPageView2"
        local view = Drequire(lua_path):create(nil,self.m_controlType)
        PopupViewController:addPopupView(view)
    else
    	if self.activityPanel then
	        self.activityPanel:onTouchFunc()
	    end
    end
end

function ActivityPageListIcon2:getDataInfo()
	-- self:removeAllChildren()
    if self:getChildByTag(121) then
        self:removeChildByTag(121)
    end
    self:setVisible(false)
    self.activityPanel = nil
	if FunOpenController:isOpen(FUN_ICON_UI_Active) then
        local pageIds = ActivityController.getInstance():getSortedActivityPageIds(self.m_controlType)
        if not table.isNilOrEmpty(pageIds) and #pageIds > 0 then
            local p_a = pageIds
            ActivityController:checkAndPrepareDyRes(p_a)
            local call_ids = ActivityController:convertPageId2CallId(pageIds)
            require("game.RedDotMgr.KpiActRedDotMgr").getInstance(self.m_controlType):checkActHasRedDots(call_ids)            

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
return ActivityPageListIcon2
