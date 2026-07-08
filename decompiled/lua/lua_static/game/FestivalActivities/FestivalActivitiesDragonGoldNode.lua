local FestivalActivitiesDragonGoldNode = class("FestivalActivitiesDragonGoldNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesDragonGoldNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesDragonGoldNode_v2_ui"
end
function FestivalActivitiesDragonGoldNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActivitiesDragonGoldNode:create(actId, ccb_ui)
	local node = FestivalActivitiesDragonGoldNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesDragonGoldNode:initNode( )
	dump("override me")
	return true
end

function FestivalActivitiesDragonGoldNode:initBase()
	self.m_dragonGoldCtl = require("game.FestivalActivities.FestivalActivitiesDragonGoldController").getInstance()
	self.m_endTime = 0
	self.ui.txt_endTime1:setString(getLang("4249875"))-- 4249875=活动重置：
end

function FestivalActivitiesDragonGoldNode:updateUI()
	local data = self.m_dragonGoldCtl:getData(self.actId)
	if not data then
		return
	end
	dump(data, "data FestivalActivitiesDragonGoldNode:updateUI")
    self.ui:setTableViewDataSource('tbl_activity', data)  
    if data[1] and data[1].nextFlushTime then
    	self.m_endTime = tonumber(data[1].nextFlushTime)
    	if self.giftAniSchedule then
			cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
			self.giftAniSchedule = nil
		end
		self.giftAniSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:updateTime() end, 1.0, false)
	end
end


function FestivalActivitiesDragonGoldNode:updateTime(dt)
	local lastTime = self.m_endTime / 1000 - LuaController:call("getWorldTime")
    if lastTime > 0 then
        self.ui.txt_endTime2:setString(format_time(lastTime))
    end
end

function FestivalActivitiesDragonGoldNode:onEnter()
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")

	self.m_dragonGoldCtl:reqData(self.actId) -- 请求数据
end

function FestivalActivitiesDragonGoldNode:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	if self.giftAniSchedule then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
		self.giftAniSchedule = nil
	end
end

function FestivalActivitiesDragonGoldNode:cellSizeForTable(tab, idx)
	if idx == 0 then
		return 450,225
	else
	    return 450,273
	end
end

return FestivalActivitiesDragonGoldNode