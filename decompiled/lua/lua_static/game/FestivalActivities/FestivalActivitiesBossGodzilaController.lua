local FestivalActivitiesBossGodzilaController = class("FestivalActivitiesBossGodzilaController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil

-------------------------------- cmd begin --------------------------------


-------------------------------- cmd end --------------------------------

local _instance = _instance or nil
function FestivalActivitiesBossGodzilaController.getInstance()
	if _instance == nil then
		_instance = FestivalActivitiesBossGodzilaController.new()
	end
	return _instance
end

function FestivalActivitiesBossGodzilaController:ctor()
	self.m_data = {}
end

function FestivalActivitiesBossGodzilaController:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FestivalActivitiesBossGodzilaController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesBossGodzilaController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = {
		hasNPC = (tonumber(tbl.hasNPC) == 1) or false,
		positionindex = tonumber(tbl.positionindex or 0),
		timeAt = tonumber(tbl.lessTime or 0),
		reward = tbl.reward
	}
	if tblData.timeAt then
		tblData.timeAt = tblData.timeAt / 1000 + getTimeStamp()
	end
	
	self.m_data[activityId] = tblData

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
end


return FestivalActivitiesBossGodzilaController