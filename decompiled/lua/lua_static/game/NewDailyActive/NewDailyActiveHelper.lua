NewDailyActiveHelper = NewDailyActiveHelper or {}

local MSG_ACCEPT_WEEKLY_REWARD_SUCCESS = "msg_acceptweeklyreward_success"
local MSG_ACCEPT_WEEKLY_REWARD_FAIL = "msg_acceptweeklyreward_fail"

local MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS = "msg_completedailytaskdirectly_success"
local MSG_COMPLETE_DAILY_TASK_DIRECTLY_FAIL = "msg_completedailytaskdirectly_fail"
local MSG_COMPLETE_DAILY_ALL_TASK_DIRECTLY_SUCCESS = "msg_completedailyAlltaskdirectly_success"

AcceptWeeklyRewardCommand = class("AcceptWeeklyRewardCommand", LuaCommandBase)
CompleteDailyTaskDirectly = class("CompleteDailyTaskDirectly", LuaCommandBase)
CompleteDailyAllTaskDirectly = class("CompleteDailyAllTaskDirectly", LuaCommandBase)

function AcceptWeeklyRewardCommand:ctor(weeklyBoxId)
	self.super.ctor(self, "week.task.reward")
	self:putParam("id", CCString:create(tostring(weeklyBoxId)))
end

function AcceptWeeklyRewardCommand:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "week.task.reward" then
		return false
	end

	local params = dict:objectForKey("params")
	if params == nil then
		return true
	end

	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		CCSafeNotificationCenter:call("postNotification", MSG_ACCEPT_WEEKLY_REWARD_FAIL, params)
		return true
	end

	CCSafeNotificationCenter:call("postNotification", MSG_ACCEPT_WEEKLY_REWARD_SUCCESS, params)
	return true
end

function CompleteDailyTaskDirectly:ctor(taskId)
	self.super.ctor(self, "daily.task.immediate.finish")
	self:putParam("id", CCString:create(tostring(taskId)))
end

function CompleteDailyTaskDirectly:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "daily.task.immediate.finish" then
		return false
	end

	local params = dict:objectForKey("params")
	if params == nil then
		return true
	end

	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		CCSafeNotificationCenter:call("postNotification", MSG_COMPLETE_DAILY_TASK_DIRECTLY_FAIL, params)
		return true
	end

	CCSafeNotificationCenter:call("postNotification", MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS, params)
	return true
end

function CompleteDailyAllTaskDirectly:ctor()
	self.super.ctor(self, "daily.task.immediate.batch")
end

function CompleteDailyAllTaskDirectly:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "daily.task.immediate.batch" then
		return false
	end

	local params = dict:objectForKey("params")
	if params == nil then
		return true
	end

	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		CCSafeNotificationCenter:call("postNotification", MSG_COMPLETE_DAILY_TASK_DIRECTLY_FAIL, params)
		return true
	end

	CCSafeNotificationCenter:call("postNotification", MSG_COMPLETE_DAILY_ALL_TASK_DIRECTLY_SUCCESS, params)
	return true
end

function GetDailyTaskFinishCost(taskId)
	local curCost = 0

	local itemInfo = DailyActiveController:call("shared"):getProperty("m_itemInfo")
	local info = itemInfo[taskId]
	if info then
		local totalTimes = info:getProperty("totalTimes")
		local times      = info:getProperty("times")
		local point      = info:getProperty("point")
		local costitem   = info:getProperty("costitem")
		curCost = math.ceil((totalTimes - times) * point / costitem)
	end

	return curCost
end

return NewDailyActiveHelper