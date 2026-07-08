local FestivalActivitiesShareController = class("FestivalActivitiesShareController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil

-------------------------------- cmd begin --------------------------------

local FestivalActivitiesShareReward = class("FestivalActivitiesShareReward", LuaCommandBase)
function FestivalActivitiesShareReward.create(activityId)
	local ret = FestivalActivitiesShareReward.new()
	ret:initWithName("festivalview.share")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesShareReward:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesShareController.getInstance():parseReward(tbl, params)
	return true
end

local FestivalActivitiesShareWatchAd = class("FestivalActivitiesShareWatchAd", LuaCommandBase)
function FestivalActivitiesShareWatchAd.create(activityId)
	local ret = FestivalActivitiesShareWatchAd.new()
	ret:initWithName("festivalview.seead")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesShareWatchAd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesShareController.getInstance():parseData(tbl, params)
	return true
end

local FestivalActivitiesShareGetReward = class("FestivalActivitiesShareGetReward", LuaCommandBase)
function FestivalActivitiesShareGetReward.create(activityId)
	local ret = FestivalActivitiesShareGetReward.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesShareGetReward:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesShareController.getInstance():parseReward(tbl, params)
	return true
end

-------------------------------- cmd end --------------------------------

local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
function FestivalActivitiesShareController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FestivalActivitiesShareController.new()
	end
	return FestivalActivitiesShareInstance
end

function FestivalActivitiesShareController:ctor()
	self.m_data = {}
end

function FestivalActivitiesShareController:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FestivalActivitiesShareController:reqReward(activityId)
	local cmd = FestivalActivitiesShareReward.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesShareController:watchAd(activityId)
	local cmd = FestivalActivitiesShareWatchAd.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesShareController:getReward(activityId)
	local cmd = FestivalActivitiesShareGetReward.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesShareController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesShareController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data then
		local tomorrow = GlobalDataCtr.getTomorrowTime()
		if not (tomorrow - 86400 <= data.lastShareTime and data.lastShareTime < tomorrow) then
			redDotNum = redDotNum + 1
		end
	end
	return redDotNum
end

function FestivalActivitiesShareController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = {}
	if params:objectForKey("rewardId") then
		tblData["rewardId"] = tostring(params:valueForKey("rewardId"):getCString())
	else
		tblData["rewardId"] = ""
	end
	if params:objectForKey("lastShareTime") then
		tblData["lastShareTime"] = math.modf(tonumber(params:valueForKey("lastShareTime"):getCString()) / 1000)
	else
		tblData["lastShareTime"] = 0
	end
	if params:objectForKey("isDouble") then
		tblData["isDouble"] = params:valueForKey("isDouble"):getCString()
	else
		tblData["isDouble"] = "0"
	end
	if params:objectForKey("hasGot") then
		tblData["hasGot"] = params:valueForKey("hasGot"):getCString()
	else
		tblData["hasGot"] = "0"
	end
	self.m_data[activityId] = tblData

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesShareController:parseReward(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local reward = params:objectForKey("rewardArray")
	if reward and reward:count() > 0 then
		PortActController:call("flyReward", reward, true)
		local rwdInfo = RewardController:call("retReward", reward)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end

	local tblData = self.m_data[activityId]
	if tblData then
		if params:objectForKey("lastShareTime") then
			tblData["lastShareTime"] = math.modf(tonumber(params:valueForKey("lastShareTime"):getCString()) / 1000)
		else
			tblData["lastShareTime"] = GlobalData:call("getTimeStamp")
		end
		if params:objectForKey("hasGot") then
			tblData["hasGot"] = params:valueForKey("hasGot"):getCString()
		else
			tblData["hasGot"] = "0"
		end
	end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesShareController:setActityAndShardId(actId, shareId)
	self.m_actId = actId
	self.m_shareId = shareId
end

--普通链接分享，初始化活动ID，shareID
function FestivalActivitiesShareController:showShareView()
	if not self.m_actId or not self.m_shareId then
		return
	end
	-- local function callback(tblData)
	-- 	if tblData.shareResult == 1 then
	-- 		self:reqReward(self.actId)
	-- 	end
	-- end
	local view = Drequire("game.CommonPopup.CommonShareView"):create(1, self.m_shareId, nil, callback, "FestivalActivities_" .. self.m_actId)
	if view and view:hasAnyShareChannel() then
		PopupViewController:addPopupView(view)
	end
end

--分享邀请码，提供完整分享链接和文本
function FestivalActivitiesShareController:shareCodeByLinkAndTxt( link, txt )
	if txt == nil then txt = "" end
	if not self.m_actId then return end
	local view = Drequire("game.CommonPopup.CommonShareView"):create(2, nil, link, nil, "FestivalActivities_" .. self.m_actId, txt)
	if view and view:hasAnyShareChannel() then
		PopupViewController:addPopupView(view)
	end
end

return FestivalActivitiesShareController