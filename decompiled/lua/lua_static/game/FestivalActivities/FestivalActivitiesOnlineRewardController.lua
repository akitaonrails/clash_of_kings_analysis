local FestivalActivitiesOnlineRewardController = class("FestivalActivitiesOnlineRewardController")

local _FestivalActivitiesOnlineRewardController = nil
function FestivalActivitiesOnlineRewardController.getInstance()
	if not _FestivalActivitiesOnlineRewardController then
		_FestivalActivitiesOnlineRewardController = FestivalActivitiesOnlineRewardController.new()
	end
	return _FestivalActivitiesOnlineRewardController
end 

function FestivalActivitiesOnlineRewardController:ctor()
	self.resetTime = 0
	self.data = {}
end 

function FestivalActivitiesOnlineRewardController:getActItems(actId)
	local data = require('game.activity.week.ActivityWeekController').getInstance():getActItems(actId)
	if data and #data > 0 and data[1].next_fresh_time then 
		self.resetTime = tonumber(data[1].next_fresh_time)
	end
    return data
end

function FestivalActivitiesOnlineRewardController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData()
	if data then
		for k,v in pairs(self.data) do
			if k == 1 then
                if v.totalCan == "1" then
                    redDotNum = redDotNum + 1
                end
            else
                if v.totalCan == "2" then
                redDotNum = redDotNum + 1
                end
			end
		end
	end
	return redDotNum
end

function FestivalActivitiesOnlineRewardController:parseData(tbl, params)
	dump(tbl)
	if tbl.time then
		self.resetTime = tonumber(tbl.time)
	end

	local activityId = tbl.infoDic.activityId
	self.activityId = activityId

	self.data = {}
	local taskItem = {}
	taskItem.totalCan = tbl.canReceived
	taskItem.totalReward = tbl.curReward
	taskItem.totalScore = tbl.limit
	taskItem.currTimes = tbl.currTimes
	taskItem.time = tbl.time
	table.insert(self.data, taskItem)

	if tbl.totalArr then
		for k, v in pairs(tbl.totalArr) do
			v.totalCount = tbl.totalCount
			table.insert(self.data, v)
		end
	end
	CCSafeNotificationCenter:postNotification("FestivalActivitiesOnlineReward_refresh")
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesOnlineRewardController:getData()
	return self.data	
end

function FestivalActivitiesOnlineRewardController:reqData(activityID)
    local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityID))	
end

return FestivalActivitiesOnlineRewardController
