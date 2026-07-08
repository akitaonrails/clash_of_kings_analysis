local FestivalActivitiesDragonGoldController = class("FestivalActivitiesDragonGoldController")

-------------------------------- getinfo cmd begin --------------------------------

local FestivalActivitiesDragonGoldInfoDataCmd = class("FestivalActivitiesDragonGoldInfoDataCmd", LuaCommandBase)
function FestivalActivitiesDragonGoldInfoDataCmd.create(activityId)
	local ret = FestivalActivitiesDragonGoldInfoDataCmd.new()
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesDragonGoldInfoDataCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesDragonGoldController.getInstance():parseData(tbl, params)
end

-------------------------------- getinfo cmd end --------------------------------

-------------------------------- Wish cmd begin --------------------------------

local FestivalActivitiesDragonGoldWishCmd = class("FestivalActivitiesDragonGoldWishCmd", LuaCommandBase)
function FestivalActivitiesDragonGoldWishCmd.create(activityId)
	local ret = FestivalActivitiesDragonGoldWishCmd.new()
	ret:initWithName("festivalview.wish")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesDragonGoldWishCmd:handleReceive(dict)
	Dprint("FestivalActivitiesDragonGoldWishCmd:handleReceive")
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesDragonGoldController.getInstance():parseWish(tbl, params)
end

-------------------------------- Wish cmd end --------------------------------

-------------------------------- getRewardInfo begin --------------------------------

local FestivalActivitiesDragonGoldRewardInfo = class("FestivalActivitiesDragonGoldRewardInfo", LuaCommandBase)
function FestivalActivitiesDragonGoldRewardInfo.create(activityId, rwdIndex, rewardType)
	local ret = FestivalActivitiesDragonGoldRewardInfo.new()
	Dprint("FestivalActivitiesDragonGoldRewardInfo ", activityId, rwdIndex)
	ret:initWithName("festivalview.reward")
	ret:putParam("rewardType", CCInteger:create(tonumber(rewardType)))
	ret:putParam("targetId", CCString:create(rwdIndex))
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesDragonGoldRewardInfo:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesDragonGoldController.getInstance():parseReward(tbl, params)
end

-------------------------------- cmd end --------------------------------

local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
function FestivalActivitiesDragonGoldController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FestivalActivitiesDragonGoldController.new()
	end
	return FestivalActivitiesShareInstance
end

function FestivalActivitiesDragonGoldController:ctor()
	self.m_data = {}
end

function FestivalActivitiesDragonGoldController:reqData(activityId)
	local cmd = FestivalActivitiesDragonGoldInfoDataCmd.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesDragonGoldController:reqWish(activityId, tblData)
	local cmd = FestivalActivitiesDragonGoldWishCmd.create(tostring(activityId), array)
	cmd:send()
end

function FestivalActivitiesDragonGoldController:reqReward(activityId, rwdIndex, rewardType)
	local cmd = FestivalActivitiesDragonGoldRewardInfo.create(tostring(activityId), rwdIndex, rewardType)
	cmd:send()
end

function FestivalActivitiesDragonGoldController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesDragonGoldController:parseData(tbl, params)
	dump(tbl, "FestivalActivitiesDragonGoldController:parseData")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	if not self.m_data[activityId] then
		self.m_data[activityId] = {}
	end

	local info = tbl

	--donate 
	if info.wishData and info.wishData.poolNum then
		self.m_data[activityId][1] = {}
		self.m_data[activityId][1].type = "wish"
		self.m_data[activityId][1].activityId = activityId
		self.m_data[activityId][1].data = info.wishData
	end

	if info.nextFlushTime then
		self.m_data[activityId][1].nextFlushTime = info.nextFlushTime
	end

	--progress1 -- 报名信息
	if info.progressSignUp then
		local maxPro = tonumber(info.progressSignUp.total_score)
		local curPro = tonumber(info.progressSignUp.process_num)
		local data = {}
		for k, v in pairs(info.progressSignUp.box_information) do
			data[#data+1] = {reward=v.reward_id, state=v.has_got, target=v.target_score, rewardIndex=v.target_id, curPro=curPro, maxPro=maxPro}
		end

		local function sortfunc(a,b)
			return tonumber(a.target) < tonumber(b.target) 
		end

		if data and #(data) > 0 then
			table.sort(data, sortfunc)
			local len = #(data)
			for i = 1, len do --插入bottom数据
				data[i].getRewardFunc = function()
					self:reqReward(activityId, data[i].rewardIndex, 0)
				end
				if i == 1 then
					data[1].bottom = "0"
				else
					data[i].bottom = data[i - 1].target
				end
			end
		end
		dump(data, "info.progressSignUp.box_information data")
		self.m_data[activityId][2] = {}
		self.m_data[activityId][2].data = data
		self.m_data[activityId][2].type = "pro1"
		self.m_data[activityId][2].activityId = activityId
		self.m_data[activityId][2].process_num = tonumber(info.progressSignUp.process_num)
	end

	--progress2 -- 参赛信息
	if info.progressInMatch then
		local maxPro = tonumber(info.progressInMatch.total_score)
		local curPro = tonumber(info.progressInMatch.process_num)
		local tempCanReward = "0"
		local warnRewardTips = getLang("4249868") -- 4249868=只有参与巨龙战役的玩家才可领取
		if info.progressInMatch.canReward then
			tempCanReward = info.progressInMatch.canReward
		end
		local data = {}
		for k, v in pairs(info.progressInMatch.box_information) do
			data[#data+1] = {reward=v.reward_id, state=v.has_got, target=v.target_score, rewardIndex=v.target_id, curPro=curPro, maxPro=maxPro, canReward = tempCanReward, cantRewardTips = warnRewardTips}
		end

		local function sortfunc(a,b)
			return tonumber(a.target) < tonumber(b.target) 
		end

		if data and #(data) > 0 then
			table.sort(data, sortfunc)
			local len = #(data)
			for i = 1, len do --插入bottom数据
				data[i].getRewardFunc = function()
					self:reqReward(activityId, data[i].rewardIndex, 1)
				end
				if i == 1 then
					data[1].bottom = "0"
				else
					data[i].bottom = data[i - 1].target
				end
			end
		end
		dump(data, "info.progressInMatch.box_information data")
		self.m_data[activityId][3] = {}
		self.m_data[activityId][3].data = data
		self.m_data[activityId][3].type = "pro2"
		self.m_data[activityId][3].activityId = activityId
		self.m_data[activityId][3].process_num = tonumber(info.progressInMatch.process_num)
		self.m_data[activityId][3].canReward = info.progressInMatch.canReward
	end

	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesDragonGoldController:parseWish(tbl, params)
	dump(tbl, "FestivalActivitiesDragonGoldController:parseWish")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	if not self.m_data[activityId] then
		self.m_data[activityId] = {}
	end

	local info = tbl

	--donate 
	if info.poolNum and info.addGoldNum then
		if self.m_data[activityId] and self.m_data[activityId][1] and self.m_data[activityId][1].data and self.m_data[activityId][1].data.poolNum then 
			dump(self.m_data[activityId][1], "self.m_data[activityId][1]")
			self.m_data[activityId][1].data.poolNum = info.poolNum
			self.m_data[activityId][1].data.addGoldNum = info.addGoldNum
			local dict = CCDictionary:create()
			dict:setObject(CCString:create(activityId), "activityId")
			CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_WISH", dict)
			CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
		end
		
	end
end

function FestivalActivitiesDragonGoldController:parseReward(tbl, params)
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	if tbl.reward then
		local allRewards = {}
		for k, v in pairs(tbl.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
		--红点提示
		local dict = CCDictionary:create()
		dict:setObject(CCString:create(activityId), "activityId")
		CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
		CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_REWARD", dict)
	end
end

function FestivalActivitiesDragonGoldController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data and #data == 3 then
		--是否可许愿
		if data[1].data then
			if data[1].data.poolNum and tonumber(data[1].data.poolNum) > 0 then
				local tinfo = ToolController:call("getToolInfoForLua", 214518)
				if tinfo and tinfo:call("getCNT") > 0 then
					redDotNum = redDotNum + 1
				end
			end
		end
		
		--进度条1
		if data[2].data then
			for i,v in ipairs(data[2].data) do
				if v.state and v.state == "2" then
					redDotNum = redDotNum + 1
				end
			end		
		end

		--进度条2
		if data[3].data then
			for i,v in ipairs(data[3].data) do
				if v.state and v.state == "2" and v.canReward and v.canReward ~= "0" then
					redDotNum = redDotNum + 1
				end
			end		
		end
	end
	return redDotNum
end

return FestivalActivitiesDragonGoldController