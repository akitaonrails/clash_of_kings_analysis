-- 【新英雄召集】
local NewActivityWeekView = class("NewActivityWeekView", PopupBaseView)

function NewActivityWeekView:create(actId )
	local view = NewActivityWeekView.new()
	Drequire("game.activity.week.NewActivityWeekView_ui"):create(view, 1)
	if view:initView(actId) then return view end
end

function NewActivityWeekView:ctor( )
    self.notifyKey = "new_activity_week_refresh"
	self.notifyTabKey = "new_activity_week_tab"
	self.tab1Source = {}
	self.tab2Source = {}
end

function NewActivityWeekView:initView( actId )
	self.actId = actId
	self.obj = ActivityController:call("getInstance"):call("getActObj", actId)

    if not self.obj then
    	return false
    end
	-- 标题
	local name = self.obj:getProperty("name")
	if name then
		self:setTitleName(name)
	end

	-- 广告图
	local spr = nil
	local sf = self.obj:getAdFrame()
	if sf ~= nil then
		spr = cc.Sprite:createWithSpriteFrame(sf)
	else
		spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
	end
	local nodesize = self.ui.m_picNode:getContentSize()
	local anchorY = CCCommonUtilsForLua:call("getPropById", actId, "anchorY")
	if anchorY == "" then
		anchorY = 0.5
	else
		anchorY = tonumber(anchorY)
		MyPrint("anchorY  ", anchorY)
		if (1 - anchorY) * spr:getContentSize().height < nodesize.height * 0.5 then
			anchorY = 1 - nodesize.height * 0.5 / spr:getContentSize().height
		elseif anchorY * spr:getContentSize().height < nodesize.height * 0.5 then
			anchorY = nodesize.height * 0.5 / spr:getContentSize().height
		end
	end
	spr:setAnchorPoint(cc.p(0, anchorY))
	spr:setPositionY(nodesize.height * 0.5)

    self.clipNode = CCClipNode:call("create", nodesize.width, nodesize.height)
    local tnode = tolua.cast(self.clipNode, "cc.Node")
    tnode:setAnchorPoint(cc.p(0, 0))
    tnode:addChild(spr)

	self.ui.m_picNode:addChild(tnode)

	-- 页签
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab1, getLang("169932"))	--105847=活动介绍
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab2, getLang("169933"))	--153765=活动内容
	
	self.ui.m_tableView1._saveOriginOffset = true
	self.ui.m_tableView2._saveOriginOffset = true

    Drequire("game.activity.week.NewActivityWeekCmd").create(self.actId, self.notifyKey)
	
	self:refresh()
	self.checkTabState = self:checkTab()
	return true
end

function NewActivityWeekView:checkTab(  )
	-- 如果只有一个标签页的话就隐藏掉标签页
	-- 0 全部  1  2 代表各自的标签
	local xmlData = CCCommonUtilsForLua:getGroupByKey('general_called_task')
	local tabs = {}
	for _, info in pairs(xmlData) do
		local tab = info.tab or '1'
		tabs[tab] = tonumber(tab)
		if tabs['1'] and tabs['2'] then
			return 0
		end
	end
	local idx = tabs['1'] or tabs['2'] or 1
	local tableView = self.ui['m_tableView'..idx]
	local viewSize = tableView:getViewSize()
	tableView:setViewSize(cc.size(viewSize.width, viewSize.height+55))
	self.ui.m_tabNode:setVisible(false)
	return idx
end

function NewActivityWeekView:refresh(params)
    if params then
		local data = dictToLuaTable(params)
		if data.taskArray then
			self:splitData(data.taskArray)
			
			self.ui:setTableViewDataSource('m_tableView1', self.tab1Source)
			self.ui:setTableViewDataSource('m_tableView2', self.tab2Source)
		end
    end
end

function NewActivityWeekView:splitData(data)
	for _, info in ipairs(data) do
		local name = CCCommonUtilsForLua:call("getPropByIdGroup", "general_called_task", info.taskId, "desc")
		local process = info.process
		local target = info.targetNum
		local reward = info.rewardId
		local isreward = info.state
		local gotype = CCCommonUtilsForLua:call("getPropByIdGroup", "general_called_task", info.taskId, "goType")
		local go = CCCommonUtilsForLua:call("getPropByIdGroup", "general_called_task", info.taskId, "goItemId")
		local tab = CCCommonUtilsForLua:call("getPropByIdGroup", "general_called_task", info.taskId, "tab")

		local infoT = {
			["name"] = name,
			["process"] = process,
			["target"] = target,
			["reward"] = reward,
			["isreward"] = isreward,
			["gotype"] = gotype,
			["go"] = go,
		}

		if tab == "1" then
			table.insert(self.tab1Source, infoT)
		elseif tab == "2" then
			table.insert(self.tab2Source, infoT)
		else
			table.insert(self.tab1Source, infoT)
		end
	end	

	local function sort(m1, m2)
		if m1.isreward == m2.isreward then
			return atoi(m1.target) < atoi(m2.target)
		else
			return atoi(m1.isreward) < atoi(m2.isreward)
		end
	end

	table.sort(self.tab1Source, sort)
	table.sort(self.tab2Source, sort)
end

function NewActivityWeekView:change(params)
	local pInt = tolua.cast(params, "CCInteger")
	if params and pInt then
		self:changeTab(pInt:getValue())
	end
end

function NewActivityWeekView:onClickTab1(  )
	self:changeTab(1)
end

function NewActivityWeekView:onClickTab2(  )
	self:changeTab(2)
end

function NewActivityWeekView:changeTab( index )
	if self.tabIndex==index then
		return
	end
	self.tabIndex = index

	if self.checkTabState ~= 0 then
		index = self.checkTabState
	end
	self.ui.m_tab1:setEnabled(index ~= 1)
	self.ui.m_tab2:setEnabled(index ~= 2)

	self.ui.m_tableView1:setVisible(index == 1)
	self.ui.m_tableView2:setVisible(index == 2)
end

function NewActivityWeekView:onEnter()
	UIComponent:call("showPopupView", 0)
	self:changeTab(1)
	registerScriptObserver(self, self.refresh, self.notifyKey)
	registerScriptObserver(self, self.change, self.notifyTabKey)
end

function NewActivityWeekView:onExit()
	unregisterScriptObserver(self, self.notifyKey)
	unregisterScriptObserver(self, self.notifyTabKey)
end

function NewActivityWeekView:onClickInfo()
	local introduce = (self.tabIndex == 1) and "154180" or "153990"
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(introduce))
    PopupViewController:call("addPopupView", view)
end

return NewActivityWeekView