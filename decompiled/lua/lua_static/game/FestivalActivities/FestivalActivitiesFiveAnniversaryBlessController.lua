local FestivalActivitiesFiveAnniversaryBlessController = class("FestivalActivitiesFiveAnniversaryBlessController")

local _FestivalActivitiesFiveAnniversaryBlessController = nil
function FestivalActivitiesFiveAnniversaryBlessController.getInstance()
	if not _FestivalActivitiesFiveAnniversaryBlessController then
		_FestivalActivitiesFiveAnniversaryBlessController = FestivalActivitiesFiveAnniversaryBlessController.new()
	end
	return _FestivalActivitiesFiveAnniversaryBlessController
end 

function FestivalActivitiesFiveAnniversaryBlessController:ctor()
	self.resetTime = 0
	self.data = {}
	self.m_configData = CCCommonUtilsForLua:getGroupByKey("newserver_buff")
end 

function FestivalActivitiesFiveAnniversaryBlessController:getActItems(actId)
	local data = require('game.activity.week.ActivityWeekController').getInstance():getActItems(actId)
	-- dump(data, "FestivalActivitiesFiveAnniversaryBlessController:getActItems+++")
	if data and #data > 0 and data[1].next_fresh_time then 
		self.resetTime = tonumber(data[1].next_fresh_time)
	end
    return data
end

function FestivalActivitiesFiveAnniversaryBlessController:getRedDotNum(activityId)
	return 0
end

function FestivalActivitiesFiveAnniversaryBlessController:parseData(tbl, params)
	self.activityId = tbl.infoDic.activityId

	self.data = tbl
	self.effectBuffTbl = {}
	dump(self.data.effectObject)
	if self.data and self.data.effectObject then
        for k,v in pairs(self.data.effectObject) do
            self.effectBuffTbl[k] = v
        end
    end
    CCSafeNotificationCenter:postNotification("FestivalActivitiesBless_refresh")
end

function FestivalActivitiesFiveAnniversaryBlessController:getData()
	return self.data	
end
function FestivalActivitiesFiveAnniversaryBlessController:reqData(activityID)
	--dump(activityID,"activityID-------")
	
    local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityID))	
end

function FestivalActivitiesFiveAnniversaryBlessController:getXMLConfigData()
	return self.m_configData
end

function FestivalActivitiesFiveAnniversaryBlessController:getEffectValueByNumT(num)
	if num == nil or num < 0 then 
		dump("error:num is nil+++")
		return 0
	end
	local ret = 0
    if self.effectBuffTbl and self.effectBuffTbl[tostring(num)] then
        ret = tonumber(self.effectBuffTbl[tostring(num)])
	end

	return ret
end

return FestivalActivitiesFiveAnniversaryBlessController
