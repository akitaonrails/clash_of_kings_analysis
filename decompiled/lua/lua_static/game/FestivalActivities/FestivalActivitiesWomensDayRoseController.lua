local FestivalActivitiesWomensDayRoseController = class("FestivalActivitiesWomensDayRoseController")

-------------------------------- getinfo cmd begin --------------------------------

local FestivalActivitiesWomensDayRoseInfoDataCmd = class("FestivalActivitiesWomensDayRoseInfoDataCmd", LuaCommandBase)
function FestivalActivitiesWomensDayRoseInfoDataCmd.create(activityId)
	local ret = FestivalActivitiesWomensDayRoseInfoDataCmd.new()
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesWomensDayRoseInfoDataCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesWomensDayRoseController.getInstance():parseData(tbl, params)
end

-------------------------------- getinfo cmd end --------------------------------

-------------------------------- getRewardInfo begin --------------------------------
local FestivalActivitiesWomensDayRoseRewardInfo = class("FestivalActivitiesWomensDayRoseRewardInfo", LuaCommandBase)
function FestivalActivitiesWomensDayRoseRewardInfo.create(activityId, rwdIndex)
	local ret = FestivalActivitiesWomensDayRoseRewardInfo.new()
	ret:initWithName("festivalview.reward")
	ret:putParam("targetId", CCString:create(rwdIndex))
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesWomensDayRoseRewardInfo:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	FestivalActivitiesWomensDayRoseController.getInstance():parseData(tbl, params)
end

local FestivalActivitiesShareInstance = FestivalActivitiesShareInstance or nil
function FestivalActivitiesWomensDayRoseController.getInstance()
	if FestivalActivitiesShareInstance == nil then
		FestivalActivitiesShareInstance = FestivalActivitiesWomensDayRoseController.new()
	end
	return FestivalActivitiesShareInstance
end

function FestivalActivitiesWomensDayRoseController:ctor()
	self.m_data = {}
end

function FestivalActivitiesWomensDayRoseController:reqData(activityId)
	local cmd = FestivalActivitiesWomensDayRoseInfoDataCmd.create(tostring(activityId))
	cmd:send()
end

function FestivalActivitiesWomensDayRoseController:reqReward(activityId, rwdIndex)
	local cmd = FestivalActivitiesWomensDayRoseRewardInfo.create(tostring(activityId), rwdIndex)
	cmd:send()
end

function FestivalActivitiesWomensDayRoseController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function FestivalActivitiesWomensDayRoseController:parseData(info, params)
	--monster
	dump(info, "FestivalActivitiesWomensDayRoseController:parseData")
	local activityId = info.infoDic.activityId
	if not activityId or activityId == "" then
		return
	end

	if not self.m_data[activityId] then
		self.m_data[activityId] = {}
	end

	--progress
	if info.box_information and info.total_score and info.process_num then
		local maxPro = tonumber(info.total_score)
		local curPro = tonumber(info.process_num)
		local data = {}
		for k, v in pairs(info.box_information) do
			data[#data+1] = {reward=v.reward_id, state=v.has_got, target=v.target_score, rewardIndex=v.target_id, curPro=curPro, maxPro=maxPro}
		end

		local function sortfunc(a,b)
			return tonumber(a.target) < tonumber(b.target) 
		end

		dump(data, "info.box_information data")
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
				data[i].showType = "16"
			end
		end
		self.m_data[activityId].progressData = data
	end

	if info.reward then
		--领奖返回数据
		dump(info.reward, "info.reward.reward")
		local allRewards = {}
		for k, v in pairs(info.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end

	--刷新界面
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)

	--红点提示
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function FestivalActivitiesWomensDayRoseController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data and data.progressData then

		--是否有可领取 进度条
		for i,v in ipairs(data.progressData) do
			if v.state and v.state == "2" then
				redDotNum = redDotNum + 1
			end
		end		
	end
	return redDotNum
end

return FestivalActivitiesWomensDayRoseController