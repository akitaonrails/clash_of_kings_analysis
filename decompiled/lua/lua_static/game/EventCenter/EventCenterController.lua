-- 赛事中心控制类
local EventCenterController = class("EventCenterController")
local _EventCenterController_ = _EventCenterController_ or nil

function EventCenterController.getInstance()
    if not _EventCenterController_ then
        _EventCenterController_ = EventCenterController.new()
    end
    return _EventCenterController_
end

function EventCenterController:ctor()
	self.canGetDailyRw = 0
end

function EventCenterController:purge()
	
end

function EventCenterController:reqDailyBoxData()

	if isCrossServerNow() then
		return 
	end 
	if CCCommonUtilsForLua:isFunOpenByKey("match_free_act") then 
		utils.requestServer('matchAct.info', nil, nil, function ( tbl )
			-- dump( tbl, 'matchAct.info' , 10)
			self:updateRewardStatus(atoi(tbl.nextFreeTime)/1000, false)
		end )
	end
end

function EventCenterController:reqDailyBoxReward()
	utils.requestServer('matchAct.reward', nil, nil, function ( tbl )
		-- dump( tbl, 'matchAct.reward' , 10)
		if tbl.rewardArray then
			createTableFlyReward(tbl.rewardArray)
		end
		self:updateRewardStatus(atoi(tbl.nextFreeTime)/1000, true)
	end )
end

function EventCenterController:updateRewardStatus(nextFreeTime, isUpdate)
	local curTime = getTimeStamp()
	self.canGetDailyRw = nextFreeTime > 0 and curTime > nextFreeTime and 1 or 0
	if isUpdate then
		postNotification("MsgUpdateEventCenterRewardStatus")
		postNotification("MsgUpdateEventCenterBubble")
	end
end

return EventCenterController