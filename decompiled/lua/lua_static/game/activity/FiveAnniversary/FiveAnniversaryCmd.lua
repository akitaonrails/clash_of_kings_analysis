-- 【五周年庆活动协议】

--------------------------------------------------------------
------------------- 周年好礼 领取主线任务奖励命令 -----------------
--------------------------------------------------------------
local ActivityFiveAnniversaryMainCmd = class("ActivityFiveAnniversaryMainCmd", LuaCommandBase)
function ActivityFiveAnniversaryMainCmd:ctor()
	local ctrl = require("game.FestivalActivities.FestivalActivitiesOnlineRewardController").getInstance()
    self:putParam("activityId", CCString:create(ctrl.activityId))
    self.super.ctor(self, "festivalview.reward")
end

function ActivityFiveAnniversaryMainCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	local rawData = dictToLuaTable(dict)
	local params = dict:objectForKey("params")
	if nil == params then
		Dprint("ERROR: ActivityFiveAnniversaryMainCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		Dprint("ERROR: ActivityFiveAnniversaryMainCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	--dump(rawData.params.rewardArray)
	createTableFlyReward(rawData.params.rewardArray)
	local rwdCtl = require("game.FestivalActivities.FestivalActivitiesOnlineRewardController").getInstance()
	rwdCtl:reqData(rwdCtl.activityId)
	return true
end

--------------------------------------------------------------
-------------------- 周年好礼 领取子任务奖励命令 -----------------
--------------------------------------------------------------
local ActivityFiveAnniversarySubCmd = class("ActivityFiveAnniversarySubCmd", LuaCommandBase)
function ActivityFiveAnniversarySubCmd:ctor(index)
	local ctrl = require("game.FestivalActivities.FestivalActivitiesOnlineRewardController").getInstance()

	self:putParam("activityId", CCString:create(ctrl.activityId))
	self:putParam("index", CCInteger:create(index-1))
    self.super.ctor(self, "festivalview.reward1")
end

function ActivityFiveAnniversarySubCmd:handleReceive(dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	local rawData = dictToLuaTable(dict)
	local params = dict:objectForKey("params")
	if nil == params then
		Dprint("ERROR: ActivityFiveAnniversarySubCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		Dprint("ERROR: ActivityFiveAnniversarySubCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	--dump(rawData.params.rewardArray)
	createTableFlyReward(rawData.params.rewardArray)
	local rwdCtl = require("game.FestivalActivities.FestivalActivitiesOnlineRewardController").getInstance()
	rwdCtl:reqData(rwdCtl.activityId)
	return true
end

--------------------------------------------------------------
-------******** 周年庆活动请求各个界面数据命令 ********------------
--------------------------------------------------------------
function createCmd(type, param1)
	if type =="cmdFiveAnniversaryMain" then
		return ActivityFiveAnniversaryMainCmd.new()
	elseif type =="cmdFiveAnniversarySub" then
		return ActivityFiveAnniversarySubCmd.new(param1)
	else
		Dprint("createCmd Error: not cmdType", type)
	end
end

return createCmd
