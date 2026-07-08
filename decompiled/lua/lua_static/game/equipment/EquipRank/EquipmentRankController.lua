local EquipmentRankController = class("EquipmentRankController")

-- 请求装备战力数据
local EquipmentRankGetData = class("EquipmentRankGetData", LuaCommandBase)
function EquipmentRankGetData.create()
	local ret = EquipmentRankGetData.new()
	ret:initWithName("equipPowerRank.getMyEquipInfo")
	return ret
end

function EquipmentRankGetData:handleReceive(dict)
	local flag, params = self:parseMsg(dict, false)
	Dprint("EquipmentRankGetData:handleReceive | parse flag = ", flag)
	if type(flag) == "boolean" then
		return flag
	end
	EquipmentRankController.getInstance():processEquipmentRankData(params)
end

-- 请求装备战力奖励
local EquipmentRankGetReward = class("EquipmentRankGetReward", LuaCommandBase)
function EquipmentRankGetReward.create(rwdIndex)
	local ret = EquipmentRankGetReward.new()
	ret:initWithName("equipPowerRank.fetchAward")
	ret:putParam("targetId", CCString:create(rwdIndex))
	return ret
end

function EquipmentRankGetReward:handleReceive(dict)
	local flag, params = self:parseMsg(dict, false)
	Dprint("EquipmentRankGetData:handleReceive | parse flag = ", flag)
	if type(flag) == "boolean" then
		return flag
	end
	EquipmentRankController.getInstance():processEquipmentRankReward(params)
end

local EquipmentRankInstance = EquipmentRankInstance or nil
function EquipmentRankController.getInstance()
	if EquipmentRankInstance == nil then
		EquipmentRankInstance = EquipmentRankController.new()
	end
	return EquipmentRankInstance
end

function EquipmentRankController:ctor()
	self.m_equipPower     = 0 -- 装备总战力
	self.m_heroEquipPower = 0 -- 英雄装备战力
	self.m_userEquipPower = 0 -- 领主装备战力
	self.m_myRankNum      = 0 -- 我的排名
	self.maxPro = 0
	self.curPro = 0
	self.tblProData = {}
	self.m_maxLocalRank = 5000
	self.m_maxGlobalRank = 5000
end

function EquipmentRankController:requestEquipmentRankData()
	local cmd = EquipmentRankGetData.create()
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
function EquipmentRankController:processEquipmentRankData(dict)
	local tbl = dictToLuaTable(dict)

	self.m_equipPower     = tonumber(tbl.equipPower)
	self.m_heroEquipPower = tonumber(tbl.heroEquipPower)
	self.m_userEquipPower = tonumber(tbl.userEquipPower)
	self.m_myRankNum      = tonumber(tbl.myRankNum)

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
				self:requestEquipmentRankReward(data[i].rewardIndex)
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	self.tblProData = data

	if dict:objectForKey("maxLocalRank") then
		self.m_maxLocalRank = tonumber(dict:valueForKey("maxLocalRank"):getCString()) or 5000
	end
	if dict:objectForKey("maxGlobalRank") then
		self.m_maxGlobalRank = tonumber(dict:valueForKey("maxGlobalRank"):getCString()) or 5000
	end

	CCSafeNotificationCenter:postNotification("MSG_EQUIPMENT_RANK_DATA")
end

function EquipmentRankController:requestEquipmentRankReward(rewardIndex)
	local cmd = EquipmentRankGetReward.create(rewardIndex)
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
function EquipmentRankController:processEquipmentRankReward(dict)
	local tbl = dictToLuaTable(dict)

	if tbl.reward then
		local allRewards = {}
		for k, v in pairs(tbl.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end
end

function EquipmentRankController:getEquipmentRankData()
	return self.tblProData
end

return EquipmentRankController