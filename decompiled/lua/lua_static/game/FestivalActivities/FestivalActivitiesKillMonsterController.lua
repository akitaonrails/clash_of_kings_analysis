local FestivalActivitiesKillMonsterController = class("FestivalActivitiesKillMonsterController")

-------------------------------- getinfo cmd begin --------------------------------
local FestivalActivitiesKillMonsterInfoDataCmd = class("FestivalActivitiesKillMonsterInfoDataCmd", LuaCommandBase)
function FestivalActivitiesKillMonsterInfoDataCmd.create(activityId)
	local ret = FestivalActivitiesKillMonsterInfoDataCmd.new()
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesKillMonsterInfoDataCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesKillMonsterController.getInstance():parseData(tbl, params)
end
-------------------------------- getinfo cmd end --------------------------------

-------------------------------- getRewardInfo begin --------------------------------
local FestivalActivitiesKillMonsterRewardInfo = class("FestivalActivitiesKillMonsterRewardInfo", LuaCommandBase)
function FestivalActivitiesKillMonsterRewardInfo.create(activityId, rewardType)
	local ret = FestivalActivitiesKillMonsterRewardInfo.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("rewardType", CCInteger:create(rewardType))
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesKillMonsterRewardInfo:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesKillMonsterController.getInstance():parseData(tbl, params)
end
------------------------------- getRewardInfo end --------------------------------

local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
function FestivalActivitiesKillMonsterController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FestivalActivitiesKillMonsterController.new()
	end
	return FestivalActivitiesShareInstance
end

function FestivalActivitiesKillMonsterController:ctor()
	self.m_data = {}
end

function FestivalActivitiesKillMonsterController:reqData(activityId)
	local cmd = FestivalActivitiesKillMonsterInfoDataCmd.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesKillMonsterController:reqReward(activityId, rewardType)
	local cmd = FestivalActivitiesKillMonsterRewardInfo.create(tostring(activityId), rewardType)
	cmd:send()
end

function FestivalActivitiesKillMonsterController:getData(activityId)
	dump(activityId, "FestivalActivitiesKillMonsterController:getData")
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesKillMonsterController:parseData(info, params)
	dump(info, "FestivalActivitiesKillMonsterController:parseData")
	local activityId = info.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	if not self.m_data[activityId] then
		self.m_data[activityId] = {}
	end

	-- data
	local tblData = {}
	if info.playerData and info.kingdomData then
		tblData.playerInfo = info.playerData
		tblData.kingdomInfo = info.kingdomData
		self.m_data[activityId] = tblData
	end

	-- reward
	if info.rewardArrayList then
		--领奖返回数据
		local allRewards = {}
		for k, v in pairs(info.rewardArrayList) do
			for _k, _v in pairs(v) do
				allRewards[#allRewards + 1] = _v
			end
		end

		local allRewards2 = {}
		for _, v in pairs(allRewards) do
			local index = v.type .. v.value.itemId
			if allRewards2[index] then
				local count1 = tonumber(allRewards2[index].value.count)
				local count2 = tonumber(v.value.count)
				allRewards2[index].value.count = tostring(math.max(count1, count2))

				local rewardAdd1 = tonumber(allRewards2[index].value.rewardAdd)
				local rewardAdd2 = tonumber(v.value.rewardAdd)
				allRewards2[index].value.rewardAdd = tostring(rewardAdd1 + rewardAdd2)
			else
				allRewards2[index] = v
			end
		end

		local allRewards3 = {}
		for _, v in pairs(allRewards2) do
			allRewards3[#allRewards3 + 1] = v
		end

		createTableFlyReward(allRewards3)
	end

	--刷新界面
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)

	--红点提示
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesKillMonsterController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data and data.playerInfo and data.kingdomInfo then
		redDotNum = redDotNum + tonumber(data.playerInfo.rewardNum)
		redDotNum = redDotNum + tonumber(data.kingdomInfo.rewardNum)
	end
	return redDotNum
end

return FestivalActivitiesKillMonsterController
