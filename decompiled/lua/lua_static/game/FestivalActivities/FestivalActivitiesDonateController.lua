local FestivalActivitiesDonateController = class("FestivalActivitiesDonateController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil

-------------------------------- cmd begin --------------------------------

-- 捐献
local FestivalActivitiesDonateDonate = class("FestivalActivitiesDonateDonate", LuaCommandBase)
function FestivalActivitiesDonateDonate.create(activityId, array)
	local ret = FestivalActivitiesDonateDonate.new()
	ret:initWithName("festivalview.donate")
	ret:putParam("activityId", CCString:create(activityId))
	ret:putParam("donate_items", array)
	return ret
end
function FestivalActivitiesDonateDonate:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesDonateController.getInstance():parseDonate(tbl, params)
end

-------------------------------- cmd end --------------------------------

local FestivalActivitiesDonateInstance = FestivalActivitiesDonateInstance or nil
function FestivalActivitiesDonateController.getInstance()
	if FestivalActivitiesDonateInstance == nil then
		FestivalActivitiesDonateInstance = FestivalActivitiesDonateController.new()
	end
	return FestivalActivitiesDonateInstance
end

function FestivalActivitiesDonateController:ctor()
	self.m_data = {}
end

function FestivalActivitiesDonateController:reqData(activityId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	festivalCmdHelper:reqData(tostring(activityId))
end

function FestivalActivitiesDonateController:reqDonate(activityId, tblData)
	local array = CCArray:create()
	for _, v in pairs(tblData) do
		local dict = CCDictionary:create()
		dict:setObject(CCString:create(v.itemId), "itemId")
		dict:setObject(CCInteger:create(v.itemNum), "itemNum")
		array:addObject(dict)
	end
	local cmd = FestivalActivitiesDonateDonate.create(tostring(activityId), array)
	cmd:send()
end

function FestivalActivitiesDonateController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesDonateController:parseData(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = {}
	if params:objectForKey("userDonateScore") then
		tblData["userDonateScore"] = tonumber(params:valueForKey("userDonateScore"):getCString())
	else
		tblData["userDonateScore"] = 0
	end
	if params:objectForKey("targetScore") then
		tblData["targetScore"] = tonumber(params:valueForKey("targetScore"):getCString())
	else
		tblData["targetScore"] = 500
	end
	local donateItemTbl = {}
	if params:objectForKey("donateItemsId") then
		local donateItem = tostring(params:valueForKey("donateItemsId"):getCString())
		local tbl = string.split(donateItem, ";")
		for _, v in pairs(tbl) do
			donateItemTbl[#donateItemTbl + 1] = v
		end
	end
	if tbl.donateData then
		tblData["donateData"] = tbl.donateData
	end
	if tbl.levelData then
		tblData["levelData"] = tbl.levelData
	end
	if tbl.critNum then
		tblData["critNum"] = tonumber(tbl.critNum)
	else
		tblData["critNum"] = 1
	end
	tblData["donateItemTbl"] = donateItemTbl

	self.m_data[activityId] = tblData

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
end

function FestivalActivitiesDonateController:parseDonate(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	local tblData = self.m_data[activityId]
	if tblData then
		if params:objectForKey("userDonateScore") then
			tblData["userDonateScore"] = tonumber(params:valueForKey("userDonateScore"):getCString())
		end
		if tbl.levelData then
			tblData["levelData"] = tbl.levelData
		end
		if tbl.critNum then
			tblData["critNum"] = tonumber(tbl.critNum)
		else
			tblData["critNum"] = 1
		end
	end

	-- 奖励
	if tbl.reward then
		local allRewards = {}
		for _, v in pairs(tbl.reward) do
			for _, v1 in pairs(v) do
				allRewards[#allRewards + 1] = v1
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

		if activityId == "57363" then
			-- local rwdArr = luaToArray(allRewards3)    
			-- PortActController:call("flyReward", rwdArr, false)
			-- local rwdInfo = RewardController:call("retReward", rwdArr)
		 --    CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
		 --    CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
			createTableFlyReward(allRewards3, false)
		else
			createTableFlyReward(allRewards3)
		end
	end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
end

return FestivalActivitiesDonateController
