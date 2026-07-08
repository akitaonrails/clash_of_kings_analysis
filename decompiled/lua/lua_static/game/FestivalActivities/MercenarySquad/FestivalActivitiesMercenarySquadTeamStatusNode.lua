-- 佣兵小队组队状态node
local FestivalActivitiesMercenarySquadTeamStatusNode = class("FestivalActivitiesMercenarySquadTeamStatusNode", cc.Node)

function FestivalActivitiesMercenarySquadTeamStatusNode:ctor()
	Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTeamStatusNode_ui"):create(self, 0)
end

function FestivalActivitiesMercenarySquadTeamStatusNode:create(params)
	local node = FestivalActivitiesMercenarySquadTeamStatusNode.new()
	if node:initNode(params) then return node end
end

function FestivalActivitiesMercenarySquadTeamStatusNode:initNode(params)
	self.msCtrl = require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadController").getInstance()
	self.type = params.type
	self:initBase()
	return true
end

function FestivalActivitiesMercenarySquadTeamStatusNode:initBase()
	if self.type == 1 then -- 任务未开始
		self.ui.m_lblTeamNum:setVisible(true)
		self.ui.m_lblTips1:setVisible(true)
		self.ui.m_lblTeamNum:setString(getLang("42804528", #self.msCtrl.myTeamInfo,  self.msCtrl:getTeamMemMaxNum()))
		self.ui.m_lblTips1:setString(getLang("42804529", self.msCtrl:getTaskActTeamMemNum()))
		if not table.isNilOrEmpty(self.msCtrl.myTeamInfo) then
			self.ui.m_layerTeam:setVisible(true)
			self.m_data = {}
			for i=1, self.msCtrl.getTeamMemMaxNum() do
				local oneData = {}
				if i <= #self.msCtrl.myTeamInfo then
					table.insert(self.m_data, #self.m_data+1, self.msCtrl.myTeamInfo[i])
				else
					table.insert(self.m_data, #self.m_data+1, oneData)
				end
			end
			self.ui:setTableViewDataSource("m_listHeadTableView", self.m_data)
		else
			self.ui.m_lblTips2:setVisible(true)
		end
		self.ui.m_nodeTaskTime:setVisible(true)
		self:update(1)
	elseif self.type == 2 then -- 任务开始未组队
		self.ui.m_nodeNoTeam:setVisible(true)
	elseif self.type == 3 then -- 任务开始无法组队
		self.ui.m_nodeTaskBegin:setVisible(true)
	end
end

function FestivalActivitiesMercenarySquadTeamStatusNode:update(t)
	local now = WorldController:call("getInstance"):call("getTime")
	if self.msCtrl.taskOpen and now/1000 < self.msCtrl.taskOpen then
		local leftTime = self.msCtrl.taskOpen - now/1000
		self.ui.m_lblTips8:setString(CC_SECTOA(leftTime))
	end
end

function FestivalActivitiesMercenarySquadTeamStatusNode:onEnter()
	-- registerScriptObserver(self, self.refreshView, "MSG_FESTIVAL_ACTIVITIES_SEND_GIFT")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function FestivalActivitiesMercenarySquadTeamStatusNode:onExit()
	-- unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_SEND_GIFT")
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
end


function FestivalActivitiesMercenarySquadTeamStatusNode:refreshView()
    
end

return FestivalActivitiesMercenarySquadTeamStatusNode