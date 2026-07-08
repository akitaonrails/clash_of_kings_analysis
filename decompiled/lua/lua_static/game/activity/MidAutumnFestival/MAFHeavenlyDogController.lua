local MAFHeavenlyDogController = class("MAFHeavenlyDogController")

-- 请求天狗数据
local MAFHeavenlyDogGetData = class("MAFHeavenlyDogGetData", LuaCommandBase)
function MAFHeavenlyDogGetData.create()
	local ret = MAFHeavenlyDogGetData.new()
	ret:initWithName("moondog.data")
	return ret
end

function MAFHeavenlyDogGetData:handleReceive(dict)
	local flag, params = self:parseMsg(dict, false)
	Dprint("MAFHeavenlyDogGetData:handleReceive | parse flag = ", flag)
	if type(flag) == "boolean" then
		return flag
	end
	MAFHeavenlyDogController.getInstance():processHeavenlyDogData(params)
end

-- 请求天狗奖励
local MAFHeavenlyDogGetReward = class("MAFHeavenlyDogGetReward", LuaCommandBase)
function MAFHeavenlyDogGetReward.create(rwdIndex)
	local ret = MAFHeavenlyDogGetReward.new()
	ret:initWithName("moondog.reward")
	ret:putParam("targetId", CCString:create(rwdIndex))
	return ret
end

function MAFHeavenlyDogGetReward:handleReceive(dict)
	local flag, params = self:parseMsg(dict, false)
	Dprint("MAFHeavenlyDogGetData:handleReceive | parse flag = ", flag)
	if type(flag) == "boolean" then
		return flag
	end
	MAFHeavenlyDogController.getInstance():processHeavenlyDogReward(params)
end

local MAFJadeRabbitInstance = MAFJadeRabbitInstance or nil
function MAFHeavenlyDogController.getInstance()
	if MAFJadeRabbitInstance == nil then
		MAFJadeRabbitInstance = MAFHeavenlyDogController.new()
	end
	return MAFJadeRabbitInstance
end

function MAFHeavenlyDogController:ctor()
	self.maxPro = 0
	self.curPro = 0
	self.tblProData = {}
end

function MAFHeavenlyDogController:requestHeavenlyDogData()
	local cmd = MAFHeavenlyDogGetData.create()
	cmd:send()
end

-- {
--     "box_information" = {
--         1 = {
--             "has_got"      = "2"
--             "reward_id"    = "240003"
--             "target_id"    = "1"
--             "target_score" = "100"
--         }
--     }
--     "process_num"     = "1000"
--     "total_score"     = "1000"
-- }
-- has_got 0-表示未获得 1-表示已领取 2-表示可领取
function MAFHeavenlyDogController:processHeavenlyDogData(dict)
	local tbl = dictToLuaTable(dict)

	self.maxPro = tonumber(tbl.total_score)
	self.curPro = tonumber(tbl.process_num)
	local data = {}
	for k, v in pairs(tbl.box_information) do
		data[#data+1] = {reward=v.reward_id, state=v.has_got, target=v.target_score, rewardIndex=v.target_id, curPro=self.curPro, maxPro=self.maxPro}
	end

	local function sortfunc(a,b)
		return tonumber(a.target) < tonumber(b.target) 
	end

	if data and #(data) > 0 then
		table.sort(data, sortfunc)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			data[i].getRewardFunc = function()
				self:requestHeavenlyDogDataReward(data[i].rewardIndex)
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	self.tblProData = data

	CCSafeNotificationCenter:postNotification("MSG_MID_AUTUMN_FESTIVAL_HEAVENLY_DOG")
	CCSafeNotificationCenter:postNotification("MSG_MID_AUTUMN_FESTIVAL_TIPS_UPDATE")
end

function MAFHeavenlyDogController:requestHeavenlyDogDataReward(rewardIndex)
	local cmd = MAFHeavenlyDogGetReward.create(rewardIndex)
	cmd:send()
end

-- {
--     "reward" = {
--         1 = {
--             "type"  = "7"
--             "value" = {
--                 "count"      = "4"
--                 "itemId"     = "200327"
--                 "para1"      = "103"
--                 "para2"      = "300"
--                 "rewardAdd"  = "1"
--                 "uuid"       = "4296e34938904896acfa9fc4e19aa8a9"
--                 "vanishTime" = "0"
--             }
--         }
--     }
-- }
function MAFHeavenlyDogController:processHeavenlyDogReward(dict)
	local tbl = dictToLuaTable(dict)

	if tbl.reward then
		local allRewards = {}
		for k, v in pairs(tbl.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end

	CCSafeNotificationCenter:postNotification("MSG_MID_AUTUMN_FESTIVAL_TIPS_UPDATE")
end

function MAFHeavenlyDogController:getHeavenlyDogData()
	return self.tblProData
end

function MAFHeavenlyDogController:getAddNumAndLeftTime()
	local addNum = 0
	local leftTime = 0
	for i = 1, #(self.tblProData) do
		if tonumber(self.tblProData[i].state) == 2 then
			addNum = addNum + 1
		end
	end
	return addNum, leftTime
end

return MAFHeavenlyDogController