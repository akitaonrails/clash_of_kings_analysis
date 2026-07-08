local FestivalActivitiesLotteryController = class("FestivalActivitiesLotteryController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 3. 界面在收到 MSG_FESTIVAL_ACTIVITIES_REFRESH_DATA 通知时播放动画并更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil

-------------------------------- cmd begin --------------------------------

local FestivalActivitiesLotteryData = class("FestivalActivitiesLotteryData", LuaCommandBase)
function FestivalActivitiesLotteryData.create(activityId)
	local ret = FestivalActivitiesLotteryData.new()
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesLotteryData:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesLotteryController.getInstance():parseData(tbl, params)
end

local FestivalActivitiesLotteryRandom = class("FestivalActivitiesLotteryRandom", LuaCommandBase)
function FestivalActivitiesLotteryRandom.create(activityId)
	local ret = FestivalActivitiesLotteryRandom.new()
	ret:initWithName("festivalview.random")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesLotteryRandom:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesLotteryController.getInstance():parseRandom(tbl, params)
end

local FestivalActivitiesLotteryReset = class("FestivalActivitiesLotteryReset", LuaCommandBase)
function FestivalActivitiesLotteryReset.create(activityId)
	local ret = FestivalActivitiesLotteryReset.new()
	ret:initWithName("festivalview.reset")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesLotteryReset:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesLotteryController.getInstance():parseReset(tbl, params)
end

local FestivalActivitiesLotteryReward = class("FestivalActivitiesLotteryReward", LuaCommandBase)
function FestivalActivitiesLotteryReward.create(activityId)
	local ret = FestivalActivitiesLotteryReward.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesLotteryReward:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesLotteryController.getInstance():parseReward(tbl, params)
end

-------------------------------- cmd end --------------------------------

local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
function FestivalActivitiesLotteryController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FestivalActivitiesLotteryController.new()
	end
	return FestivalActivitiesShareInstance
end

function FestivalActivitiesLotteryController:ctor()
	self.m_data = {}
end

function FestivalActivitiesLotteryController:reqData(activityId)
	local cmd = FestivalActivitiesLotteryData.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesLotteryController:reqRandom(activityId)
	local cmd = FestivalActivitiesLotteryRandom.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesLotteryController:reqReset(activityId)
	local cmd = FestivalActivitiesLotteryReset.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesLotteryController:reqReward(activityId)
	local cmd = FestivalActivitiesLotteryReward.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesLotteryController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesLotteryController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = {}
	if params:objectForKey("rewardId") then
		tblData["rewardId"] = tostring(params:valueForKey("rewardId"):getCString())
		local cacheData = GlobalData:call("getCachedRewardData", tblData["rewardId"])
		if not cacheData then GlobalData:call("requestRewardData", tblData["rewardId"]) end
	else
		tblData["rewardId"] = ""
	end
	if params:objectForKey("rewardId2") then --街机投币的奖励id0;id1
		tblData["jiejiRwd"] = string.split(tostring(params:valueForKey("rewardId2"):getCString()), ";")
		for k,rwdid in pairs(tblData.jiejiRwd) do
			local cacheData = GlobalData:call("getCachedRewardData", rwdid)
			if not cacheData then GlobalData:call("requestRewardData", rwdid) end
		end
	else
		tblData["jiejiRwd"] = {}
	end
	if params:objectForKey("randomReward") then
		local tbl = {}
		local tblReward = string.split(tostring(params:valueForKey("randomReward"):getCString()), "|")
		for i = 1, #tblReward do
			local tblRewardCell = string.split(tblReward[i], ";")
			if #tblRewardCell == 2 then
				local tblCell = {
					type  = "7",
					value = {
						id  = tblRewardCell[1],
						num = tblRewardCell[2]
					}
				}
				tbl[#tbl + 1] = tblCell
			end
		end
		tblData["randomReward"] = tbl
	else
		tblData["randomReward"] = {}
	end
	if params:objectForKey("canRewardCount") then
		tblData["canRewardCount"] = tonumber(params:valueForKey("canRewardCount"):getCString())
	else
		tblData["canRewardCount"] = 0
	end
	if params:objectForKey("canResetRewardCount") then
		tblData["canResetRewardCount"] = tonumber(params:valueForKey("canResetRewardCount"):getCString())
	else
		tblData["canResetRewardCount"] = 0
	end
	if params:objectForKey("canRandomCount") then --可以抽奖次数
		tblData["canRandomCount"] = tonumber(params:valueForKey("canRandomCount"):getCString())
	else
		tblData["canRandomCount"] = 0
	end
	if params:objectForKey("currentBox") then --当前箱子类型 0:小箱子 1:大箱子 
		tblData["currentBox"] = tonumber(params:valueForKey("currentBox"):getCString())+1
		tblData.rewardId = tblData.jiejiRwd[tblData.currentBox]
	else
		tblData["currentBox"] = -1 
	end
	---总领奖次数
	if tbl.total then
		tblData["totalReward"] = tonumber(tbl.total)
	end
	self.m_data[activityId] = tblData

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesLotteryController:getRedDotNum(activityId)
	local redDotNum = 0
	local itemId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", tostring(activityId), "para1")
	if itemId then
		local cnt = getToolCount(itemId)
		local tblData = self.m_data[activityId]
		if tblData and tblData.canRandomCount then 
			redDotNum = math.min(cnt, tblData.canRandomCount)
		end
	end
	return redDotNum
end 

function FestivalActivitiesLotteryController:parseRandom(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = self.m_data[activityId]
	if tblData then
		if params:objectForKey("newRandomReward") then
			local tbl = {}
			local tblReward = string.split(tostring(params:valueForKey("newRandomReward"):getCString()), "|")
			for i = 1, #tblReward do
				local tblRewardCell = string.split(tblReward[i], ";")
				if #tblRewardCell == 2 then
					local tblCell = {
						type  = "7",
						value = {
							id  = tblRewardCell[1],
							num = tblRewardCell[2]
						}
					}
					tbl[#tbl + 1] = tblCell
				end
			end
			tblData["randomReward"] = tbl
		else
			tblData["randomReward"] = {}
		end
		tblData.oldBox = tblData.currentBox
		if params:objectForKey("nextBox") then --下一个箱子类型 0:小箱子 1:大箱子 
			tblData["currentBox"] = tonumber(params:valueForKey("nextBox"):getCString())+1
			tblData.rewardId = tblData.jiejiRwd[tblData.currentBox]
			tblData.canRandomCount = tblData.canRandomCount - 1
		else
			tblData["currentBox"] = -1 
		end
	end

	-- 通知界面播放动画
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_REFRESH_DATA", dict)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesLotteryController:parseReset(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = self.m_data[activityId]
	if tblData then
		tblData["randomReward"] = {}
		if params:objectForKey("canResetRewardCount") then
			tblData["canResetRewardCount"] = tonumber(params:valueForKey("canResetRewardCount"):getCString())
		else
			tblData["canResetRewardCount"] = 0
		end
	end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
end

function FestivalActivitiesLotteryController:parseReward(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	-- 获取道具的动画，更新道具数量需服务器另外推送
	local reward = params:objectForKey("randomReward")
	if reward then
		local tbl = {}
		local tblReward = string.split(tostring(reward:getCString()), "|")
		for i = 1, #tblReward do
			local tblRewardCell = string.split(tblReward[i], ";")
			if #tblRewardCell == 2 then
				local tblCell = {
					type  = "7",
					value = {
						itemId    = tblRewardCell[1],
						rewardAdd = tblRewardCell[2]
					}
				}
				tbl[#tbl + 1] = tblCell
			end
		end
		PortActController:call("flyReward", luaToArray(tbl), true)
	end

	local tblData = self.m_data[activityId]
	if tblData then
		tblData["randomReward"] = {}
		if params:objectForKey("canRewardCount") then
			tblData["canRewardCount"] = tonumber(params:valueForKey("canRewardCount"):getCString())
		else
			tblData["canRewardCount"] = 0
		end
	end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

return FestivalActivitiesLotteryController
