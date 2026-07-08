local FestivalActivitiesRankRwdsNode = class("FestivalActivitiesRankRwdsNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRankRwdsNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRankRwdsNode_v2_ui"
end
local BattlefieldController = require('game.Battlefield.BattlefieldController')

function FestivalActivitiesRankRwdsNode:ctor(actId, ccb_ui)
	dump(ccb_ui, "FestivalActivitiesRankRwdsNode:ctor+++")
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.rwdCtl = require("game.FestivalActivities.FestivalActivitiesRankRwdsCtlr").getInstance()
	self.actId = actId or actId_ShaLuZhiWang
	self.rwdCtl:reqData(self.actId)
	
end

function FestivalActivitiesRankRwdsNode:create(actId, ccb_ui)
	local node = FestivalActivitiesRankRwdsNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesRankRwdsNode:initNode( )
	dump("override me")
	
	return true
end

function FestivalActivitiesRankRwdsNode:refreshUI()
	dump(self.actId,"FestivalActivitiesRankRwdsNode:initBase+++")
	local items = self.rwdCtl:getData()
	self.ui:setTableViewDataSource('m_tableView', items)
	self:updateTime()
end

-- 4249821=任务重置：
-- 4249847=杀戮战场开启中：
-- 4249848=杀戮战场未开启：
function FestivalActivitiesRankRwdsNode:updateTime()
	local offTime = self.rwdCtl.resetTime/1000 - getWorldTime()
    if offTime > 0 then
        self.ui.m_timeLabelR:setString(format_time(offTime))
    else
        self.ui.m_timeLabelR:setString("00:00:00")
    end

    local _state = BattlefieldController.getInstance().v_ancestralState
	local _time = BattlefieldController.getInstance().v_ancestralTime - GlobalData:call("getTimeStamp")
	_time = _time - 1
	if _time > 0 then
		if _state==1 then
			self.ui.m_labelTipsLeft:setString(getLang("4249848"))
			self.ui.m_labelTipsRight:setString(CC_SECTOA(_time))
		else
			self.ui.m_labelTipsLeft:setString(getLang("4249847"))
			self.ui.m_labelTipsRight:setString(CC_SECTOA(_time))
		end
	else
		local curTime = getWorldTime()
		self.isReqTime = self.isReqTime or curTime
		if (curTime - self.isReqTime) >= 10 then 
			self.isReqTime = curTime
			BattlefieldController.getInstance():reqInfo()
		end
	end
end

function FestivalActivitiesRankRwdsNode:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function FestivalActivitiesRankRwdsNode:onTouchEnded(x, y)
	
end

function FestivalActivitiesRankRwdsNode:onEnter()
	local _time = BattlefieldController.getInstance().v_ancestralTime - GlobalData:call("getTimeStamp")
	if _time <= 0 then
		self.isReqTime = getWorldTime()
		BattlefieldController.getInstance():reqInfo()
	end
    self.updateTimeId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)

      registerScriptObserver(self, self.refreshUI, "FestivalActivitiesRankRwdsView_refresh")
end

function FestivalActivitiesRankRwdsNode:onExit()
    if self.updateTimeId then
        self:getScheduler():unscheduleScriptEntry(self.updateTimeId)
        self.updateTimeId = nil
    end
    unregisterScriptObserver(self, "FestivalActivitiesRankRwdsView_refresh")
end

return FestivalActivitiesRankRwdsNode