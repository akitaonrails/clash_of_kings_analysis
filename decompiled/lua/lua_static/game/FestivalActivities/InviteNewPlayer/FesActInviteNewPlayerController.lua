local FesActInviteNewPlayerController = class("FesActInviteNewPlayerController")



local FesActInviteNewPlayerBindCmd = class("FesActInviteNewPlayerBindCmd", LuaCommandBase)
function FesActInviteNewPlayerBindCmd.create(activityId, code)
	local ret = FesActInviteNewPlayerBindCmd.new()
	ret:initWithName("festivalview.bindfriend")
	ret:putParam("activityId", CCString:create(activityId))
	ret:putParam("code", CCString:create(code))
	return ret
end

function FesActInviteNewPlayerBindCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FesActInviteNewPlayerController.getInstance():parseBind(tbl, params)
end

local FesActInviteNewPlayerRewardCmd = class("FesActInviteNewPlayerRewardCmd", LuaCommandBase)
function FesActInviteNewPlayerRewardCmd.create(activityId, taskId)
	MyPrint("FesActInviteNewPlayerRewardCmd.create~~~~",activityId, taskId)
	local ret = FesActInviteNewPlayerRewardCmd.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(activityId))
	ret:putParam("taskId", CCString:create(taskId))
	return ret
end

function FesActInviteNewPlayerRewardCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	dump(tbl,"FesActInviteNewPlayerRewardCmd:handleReceive~~~")
	if type(tbl) == "boolean" then
		return tbl
	end
	FesActInviteNewPlayerController.getInstance():parseReward(tbl, params)
end

local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
function FesActInviteNewPlayerController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FesActInviteNewPlayerController.new()
	end
	return FestivalActivitiesShareInstance
end

function FesActInviteNewPlayerController:ctor()
	self.m_data = {}
end

function FesActInviteNewPlayerController:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FesActInviteNewPlayerController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FesActInviteNewPlayerController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = {}
	if params:objectForKey("isNewUser") and tostring(params:valueForKey("isNewUser"):getCString()) == "1" then
		tblData["isNewUser"] = true
	else
		tblData["isNewUser"] = false
	end

	if params:objectForKey("useCode") then
		tblData["useCode"] = tostring(params:valueForKey("useCode"):getCString())
	else
		tblData["useCode"] = ""
	end

	if params:objectForKey("taskBindArray") then
		tblData["taskBindArray"] = arrayToLuaTable(params:objectForKey("taskBindArray"))
	else
		tblData["taskBindArray"] = {}
	end

	if params:objectForKey("code") then
		tblData["code"] = tostring(params:valueForKey("code"):getCString())
	else
		tblData["code"] = ""
	end

	if params:objectForKey("bindRewardId") then
		tblData["bindRewardId"] = tostring(params:valueForKey("bindRewardId"):getCString())
	else
		tblData["bindRewardId"] = ""
	end

	if params:objectForKey("inviteNum") then
		tblData["inviteNum"] = tostring(params:valueForKey("inviteNum"):getCString())
	else
		tblData["inviteNum"] = ""
	end

	if params:objectForKey("inviteNumMax") then
		tblData["inviteNumMax"] = tostring(params:valueForKey("inviteNumMax"):getCString())
	else
		tblData["inviteNumMax"] = ""
	end

	self.m_data[activityId] = tblData
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)


	local callFriendsCtrl = require("game.activity.CallFriends.CallFriendsController").getInstance()
    callFriendsCtrl:initData(activityId)
    callFriendsCtrl:reqUIData()
    callFriendsCtrl:reqRebateScoreUiData()
	callFriendsCtrl:reqDailyMissionFriendData()
end

function FesActInviteNewPlayerController:reqBind(activityId, code)
	local cmd = FesActInviteNewPlayerBindCmd.create(activityId, code)
	cmd:send()
end

function FesActInviteNewPlayerController:reqReward(activityId, taskId)
	local cmd = FesActInviteNewPlayerRewardCmd.create(activityId, taskId)
	cmd:send()
end

function FesActInviteNewPlayerController:parseBind( tbl, params )
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end
	tbl["useCode"] = tostring(tbl.infoDic.code)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	self:reqData(activityId)
end

function FesActInviteNewPlayerController:getRedDotNum(activityId)
	local tbl = self:getData(activityId)
	if tbl == nil or tbl.taskBindArray == nil then
		return 0
	end
	local countNum = 0
	for k, v in pairs(tbl.taskBindArray or {}) do
        if v.taskAlreadyReward == "0" and tonumber(v.taskTargetNum) <= tonumber(v.taskProcessNum) then 
            countNum = countNum + 1
        end
    end
	local callFriendsCtrl = require("game.activity.CallFriends.CallFriendsController").getInstance()
    countNum = countNum + callFriendsCtrl.dotCount1
    			+ callFriendsCtrl.dotCount2
    			+ callFriendsCtrl.dotCount3
   	
	return countNum
end


function FesActInviteNewPlayerController:parseReward(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local rwdArr = params:objectForKey("rewardArray")
	if rwdArr and rwdArr:count() > 0 then
		PortActController:call("flyReward", rwdArr, true)
		local rwdInfo = RewardController:call("retReward", rwdArr)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
		CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
	end

	self:reqData(activityId)
end

function FesActInviteNewPlayerController:getActivityShareUrl()
	local activityID = "32230300"
	local url = CCCommonUtilsForLua:call("getPropByIdGroup","data_config", activityID, "k4")
	return url
end

return FesActInviteNewPlayerController