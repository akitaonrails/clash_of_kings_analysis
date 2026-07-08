-- 【周常活动协议】
-- 【2018.1.23 awen】

local QUEST_DATA = 55
local ACTIVITY_COMMPN_INFO = 3
local ACTIVITY_COMMPN_CLAIM = 55

--------------------------------------------------------------
-- 获取活动进度
local ActivityWeekCmd = class("ActivityWeekCmd", LuaCommandBase)
function ActivityWeekCmd:ctor(  )
	Dprint("ActivityWeekCmd:ctor")
	self.super.ctor(self, "trigger.activity")
	self:putParam("type", CCInteger:create(tonumber(QUEST_DATA)))
	self:putParam("request_flag", CCString:create(tostring(ACTIVITY_COMMPN_INFO)))
end

function ActivityWeekCmd:handleReceive( dict )
	local data, params = self:parseMsg(dict)
	if (type(data) == "boolean") then
		return data
	end
	if atoi(data.infoDic.type) ~= QUEST_DATA then
		return false
	end
	CCSafeNotificationCenter:postNotification("activity_week_refresh")
	CCSafeNotificationCenter:postNotification("LordUpView.refresh")
	return true
end

--------------------------------------------------------------
-- 领取活动奖励
local ActivityWeekClaimCmd = class("ActivityWeekClaimCmd", LuaCommandBase)

function ActivityWeekClaimCmd:ctor( taskId )
	Dprint("ActivityWeekClaimCmd new", taskId)
	self.super.ctor(self, "trigger.activity")
	self:putParam("type", CCInteger:create(tonumber(ACTIVITY_COMMPN_CLAIM)))
	self:putParam("key_client_event_var1", CCInteger:create(tonumber(taskId)))
end

function ActivityWeekClaimCmd:handleReceive(dict)
	local data, params = self:parseMsg(dict)
	if (type(data) == "boolean") then
		return data
	end
	if atoi(data.infoDic.type) ~= ACTIVITY_COMMPN_CLAIM then
		return false
	end

	return true
end
--------------------------------------------------------------
local QUEST_DATA_RANK = 57
local ActivityRankCmd = class('ActivityRankCmd', LuaCommandBase)
-- 获取排行榜，排行榜的数据通过push_trigger_rank获得
function ActivityRankCmd:ctor( actId )
	Dprint('ActivityRankCmd:ctor',actId)
	self.super.ctor(self, "trigger.activity")
	self:putParam("type", CCInteger:create(tonumber(QUEST_DATA_RANK)))
	self:putParam("key_client_event_var1", CCInteger:create(tonumber(actId)))
end

function ActivityRankCmd:handleReceive( dict )
	local data, params = self:parseMsg(dict)
	if (type(data) == "boolean") then
		return data
	end
	if atoi(data.infoDic.type) ~= QUEST_DATA_RANK then
		return false
	end
	
	CCSafeNotificationCenter:postNotification("activity_week_refresh")
	CCSafeNotificationCenter:postNotification("LordUpView.refresh")
	return true
end


--------------------------------------------------------------
function createCmd( type,param1 )
	if type =="cmdActivityWeekGet" then
		return ActivityWeekCmd.new()
	elseif type =="cmdActivityWeekClaim" then
		return ActivityWeekClaimCmd.new(param1)
	elseif type == 'cmdActivityRank' then
		return ActivityRankCmd.new(param1)
	else
		Dprint("createCmd Error: not cmdType", type)
	end
end

return createCmd
