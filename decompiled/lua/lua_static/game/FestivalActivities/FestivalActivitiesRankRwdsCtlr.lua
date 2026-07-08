local FestivalActivitiesRankRwdsCtlr = class("FestivalActivitiesRankRwdsCtlr")

local _FestivalActivitiesRankRwdsCtlr = nil
function FestivalActivitiesRankRwdsCtlr.getInstance()
	if not _FestivalActivitiesRankRwdsCtlr then 
		_FestivalActivitiesRankRwdsCtlr = FestivalActivitiesRankRwdsCtlr.new()
	end
	return _FestivalActivitiesRankRwdsCtlr
end 

function FestivalActivitiesRankRwdsCtlr:ctor()
	self.resetTime = 0
	self.data = {}
end 

function FestivalActivitiesRankRwdsCtlr:getActItems( actId )
	local data = require('game.activity.week.ActivityWeekController').getInstance():getActItems(actId)
	-- dump(data, "FestivalActivitiesRankRwdsCtlr:getActItems+++")
	if data and #data > 0 and data[1].next_fresh_time then 
		self.resetTime = tonumber(data[1].next_fresh_time)
	end
    return data
end


function FestivalActivitiesRankRwdsCtlr:parseData( tbl, params)
	dump(tbl,"FestivalActivitiesRankRwdsCtlr:parseData")
	if tbl.nextRefreshTime then
		self.resetTime = tonumber(tbl.nextRefreshTime)
	end

	local activityId = tbl.infoDic.activityId

	self.data = {}

	local textStr  =  string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para1"),"|")
    local textArray = {}
	for i=1,#textStr do
	    local text = string.split(textStr[i],";")
	    if #text > 1 and text[1] ~= "" then
	    	textArray[text[1]] = text[2]
	    end		
	end

	if tbl.taskDataArray then

		for k,v in pairs(tbl.taskDataArray) do
			local item = {}
			item.process = 	v.process
			item.taskId = v.taskId
			item.reward = v.taskReward
			item.target = v.targetNum
			item.title = v.titleParam	
			item.isreward = v.finishCount
			item.name = textArray[v.taskId]
			table.insert(self.data,item)
		end

	end

	function sortByOrder(a,b)
		local isRewardA = tonumber(a.isreward) or 0
		local isRewardB = tonumber(b.isreward) or 0
		if isRewardA == isRewardB then
			local processA = tonumber(a.process) or 0
			local processB = tonumber(b.process) or 0
			local targetA = tonumber(a.target) or 0
			local targetB = tonumber(b.target) or 0
			local isCompA = processA >= targetA
			local isCompB = processB >= targetB
			if isCompA == isCompB then
				return tonumber(a.taskId) < tonumber(b.taskId)
			else
				return isCompA
			end
		else
			return isRewardA < isRewardB
		end

        return tonumber(a.taskId) < tonumber(b.taskId)
    end

    table.sort( self.data, sortByOrder )

    CCSafeNotificationCenter:postNotification("FestivalActivitiesRankRwdsView_refresh")
   

	
end

function FestivalActivitiesRankRwdsCtlr:getData( )
	return self.data	
end
function FestivalActivitiesRankRwdsCtlr:reqData( activityID)
	dump(activityID,"activityID-------")
    local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityID))	
end

return FestivalActivitiesRankRwdsCtlr