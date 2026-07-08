local FestivalActivitiesDragonCaveController = class("FestivalActivitiesDragonCaveController")

-------------------------------- getinfo cmd begin --------------------------------

local FestivalActivitiesDragonCaveInfoDataCmd = class("FestivalActivitiesDragonCaveInfoDataCmd", LuaCommandBase)
function FestivalActivitiesDragonCaveInfoDataCmd.create(activityId)
	local ret = FestivalActivitiesDragonCaveInfoDataCmd.new()
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesDragonCaveInfoDataCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesDragonCaveController.getInstance():parseData(tbl, params)
end

-------------------------------- getinfo cmd end --------------------------------

-------------------------------- donate cmd begin --------------------------------

local FestivalActivitiesDragonCaveDonateCmd = class("FestivalActivitiesDragonCaveDonateCmd", LuaCommandBase)
function FestivalActivitiesDragonCaveDonateCmd.create(activityId, array)
	local ret = FestivalActivitiesDragonCaveDonateCmd.new()
	ret:initWithName("festivalview.donate")
	ret:putParam("activityId", CCString:create(activityId))
	ret:putParam("donate_items", array)
	return ret
end

function FestivalActivitiesDragonCaveDonateCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesDragonCaveController.getInstance():parseData(tbl, params)
end

-------------------------------- donate cmd end --------------------------------

-------------------------------- getRewardInfo begin --------------------------------
local FestivalActivitiesDragonCaveRewardInfo = class("FestivalActivitiesDragonCaveRewardInfo", LuaCommandBase)
function FestivalActivitiesDragonCaveRewardInfo.create(activityId, rwdIndex)
	local ret = FestivalActivitiesDragonCaveRewardInfo.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("targetId", CCString:create(rwdIndex))
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesDragonCaveRewardInfo:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesDragonCaveController.getInstance():parseData(tbl, params)
end

local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
function FestivalActivitiesDragonCaveController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FestivalActivitiesDragonCaveController.new()
	end
	return FestivalActivitiesShareInstance
end

function FestivalActivitiesDragonCaveController:ctor()
	self.m_data = {}
end

function FestivalActivitiesDragonCaveController:reqData(activityId)
	local cmd = FestivalActivitiesDragonCaveInfoDataCmd.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesDragonCaveController:reqReward(activityId, rwdIndex)
	local cmd = FestivalActivitiesDragonCaveRewardInfo.create(tostring(activityId), rwdIndex)
	cmd:send()
end

function FestivalActivitiesDragonCaveController:reqDonate(activityId, tblData)
	if activityId and tblData then
		dump(tblData, "FestivalActivitiesDragonCaveController:reqDonate " .. activityId)
		local array = CCArray:create()
		for _, v in pairs(tblData) do
			local dict = CCDictionary:create()
			dict:setObject(CCString:create(v.itemId), "itemId")
			dict:setObject(CCInteger:create(v.itemNum), "itemNum")
			array:addObject(dict)
		end
		local cmd = FestivalActivitiesDragonCaveDonateCmd.create(tostring(activityId), array)
		cmd:send()
	end
end


function FestivalActivitiesDragonCaveController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesDragonCaveController:parseData(tbl, params)
	--monster
	dump(tbl, "FestivalActivitiesDragonCaveController:parseData")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	if not self.m_data[activityId] then
		self.m_data[activityId] = {}
	end

	local info = tbl
	if tbl.data then -- 是抽奖返回数据 
		info = tbl.data
		--领取奖励
		if tbl.donate and tbl.donate.reward and tbl.donate.reward then
			dump(tbl.donate.reward, "tbl.donate.reward")
			local allRewards = {}
			for _, v in pairs(tbl.donate.reward) do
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

			createTableFlyReward(allRewards3)
		end
	end
	if tbl.reward and tbl.reward.reward then
		--领奖返回数据
		dump(tbl.reward.reward, "tbl.reward.reward")
		local allRewards = {}
		for k, v in pairs(tbl.reward.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end
	
	if info.npc then
		self.m_data[activityId].monsterData = info.npc
	end

	--progress
	if info.process then
		local maxPro = tonumber(info.process.total_score)
		local curPro = tonumber(info.process.process_num)
		local data = {}
		for k, v in pairs(info.process.box_information) do
			data[#data+1] = {reward=v.reward_id, state=v.has_got, target=v.target_score, rewardIndex=v.target_id, curPro=curPro, maxPro=maxPro}
		end

		local function sortfunc(a,b)
			return tonumber(a.target) < tonumber(b.target) 
		end

		dump(data, "info.process.box_information data")
		if data and #(data) > 0 then
			table.sort(data, sortfunc)
			local len = #(data)
			for i = 1, len do --插入bottom数据
				data[i].getRewardFunc = function()
					self:reqReward(activityId, data[i].rewardIndex)
				end
				if i == 1 then
					data[1].bottom = "0"
				else
					data[i].bottom = data[i - 1].target
				end
			end
		end
		self.m_data[activityId].progressData = data
	end

	--donate 
	if info.donate and info.donate.donateItemsId then
		self.m_data[activityId].donateItemTbl = string.split(info.donate.donateItemsId, ";")
	end

	

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	--红点提示
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesDragonCaveController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data and data.monsterData and data.progressData then
		--是否有资源田
		if data.monsterData.pointId and tonumber(data.monsterData.pointId) > 0 then
			redDotNum = redDotNum + 1
		end

		--是否有可领取 进度条
		for i,v in ipairs(data.progressData) do
			if v.state and v.state == "2" then
				redDotNum = redDotNum + 1
			end
		end		
	end
	return redDotNum
end

return FestivalActivitiesDragonCaveController