local FestivalActivitiesOnlineRewardNode = class("FestivalActivitiesOnlineRewardNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesOnlineRewardNode_ui"

local BattlefieldController = require('game.Battlefield.BattlefieldController')

function FestivalActivitiesOnlineRewardNode:ctor(actId, ccb_ui)
	dump(ccb_ui, "FestivalActivitiesOnlineRewardNode:ctor+++")
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.rwdCtl = require("game.FestivalActivities.FestivalActivitiesOnlineRewardController").getInstance()
	self.actId = actId
	self.rwdCtl:reqData(self.actId)
	
end

function FestivalActivitiesOnlineRewardNode:create(actId, ccb_ui)
	local node = FestivalActivitiesOnlineRewardNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesOnlineRewardNode:initNode( )
	dump("override me")
	
	return true
end

function FestivalActivitiesOnlineRewardNode:refreshUI()
	local items = self.rwdCtl:getData()
	dump(items)
	self.ui:setTableViewDataSource('m_tableView', items)
end

function FestivalActivitiesOnlineRewardNode:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function FestivalActivitiesOnlineRewardNode:onTouchEnded(x, y)
	
end

function FestivalActivitiesOnlineRewardNode:onEnter()
	registerScriptObserver(self, self.refreshUI, "FestivalActivitiesOnlineReward_refresh")
end

function FestivalActivitiesOnlineRewardNode:onExit()
    unregisterScriptObserver(self, "FestivalActivitiesOnlineReward_refresh")
end

return FestivalActivitiesOnlineRewardNode
