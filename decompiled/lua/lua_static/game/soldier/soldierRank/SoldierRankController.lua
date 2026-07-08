local SoldierRankController = class("SoldierRankController")

-- 请求士兵排行榜信息
local ReqBuildRankGetData = class("ReqBuildRankGetData", LuaCommandBase)
function ReqBuildRankGetData.create()
	local ret = ReqBuildRankGetData.new()
	ret:initWithName("soldierThemeRank.info")
	return ret
end

function ReqBuildRankGetData:handleReceive(dict)
	local flag, params = self:parseMsg(dict, false)
	Dprint("ReqBuildRankGetData:handleReceive | parse flag = ", flag)
	if type(flag) == "boolean" then
		return flag
	end
	SoldierRankController.getInstance():processSoldierRankData(params)
end

-- 请求进度条奖励
local SoldierRankGetReward = class("SoldierRankGetReward", LuaCommandBase)
function SoldierRankGetReward.create(rwdIndex)
	local ret = SoldierRankGetReward.new()
	ret:initWithName("soldierThemeRank.reward")
	ret:putParam("id", CCString:create(rwdIndex))
	return ret
end

function SoldierRankGetReward:handleReceive(dict)
	local flag, params = self:parseMsg(dict, false)
	Dprint("SoldierRankGetReward:handleReceive | parse flag = ", flag)
	if type(flag) == "boolean" then
		return flag
	end
	SoldierRankController.getInstance():processRankReward(params)
end

local BuildRankInstance = BuildRankInstance or nil
function SoldierRankController.getInstance()
	if BuildRankInstance == nil then
		BuildRankInstance = SoldierRankController.new()
	end
	return BuildRankInstance
end

function SoldierRankController:ctor()
	self.myScoreNum     = 0 -- 总积分
	self.myLocalRankNum      = 0 -- 本服排名
	self.myGlobalRankNum = 0 --全服排名
	self.maxPro = 0
	self.curPro = 0
	self.tblProData = {}
	self.m_curPhase = 0 -- 当前期
	self.m_phaseStartTime = 0 --当前期起始时间
    self.m_phaseEndTime = 0 -- 当前期结束时间
	self.rankRuleData = {}
	self:initXMLData()
end

function SoldierRankController:initXMLData()
	local soldierRankData = CCCommonUtilsForLua:getGroupByKey("soldier_theme_rank")
	for k,v in pairs(soldierRankData) do
		local type = tonumber(v.type)
		if not self.rankRuleData[type] then
			self.rankRuleData[type] = {data = {},isOpen = false,score = 0}
		end
		table.insert(self.rankRuleData[type].data,v)
	end
end

function SoldierRankController:getRuleData()
	local res = {}
	for k,v in ipairs4ScatteredT(self.rankRuleData) do
		table.sort(v.data, function(a,b)
			return tonumber(a.id) < tonumber(b.id)
		end)
		v.isOpen = false
		table.insert(res, v)
	end
	return res
end

function SoldierRankController:requestRankData()
	local cmd = ReqBuildRankGetData.create()
	cmd:send()
end

function SoldierRankController:processSoldierRankData(dict)
	local tbl = dictToLuaTable(dict)
	-- dump(tbl, "hxq SoldierRankController", 10)
	self.myScoreNum = tonumber(tbl.now_score)
	self.myLocalRankNum  = tonumber(tbl.self_rank)
	self.myGlobalRankNum = tonumber(tbl.self_global_rank)
	self.maxPro = tonumber(tbl.total_score) or 99999999999
    self.curPro = tonumber(tbl.now_score)
	local data = {}
	for k, v in pairs(tbl.score_reward) do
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
				self:reqSoldierRankReward(data[i].rewardIndex)
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	self.tblProData = data
	for k,v in pairs(tbl.score_detail) do
		local type = tonumber(v.type)
		local score = tonumber(v.score)
		self.rankRuleData[type].score = score
	end
	CCSafeNotificationCenter:postNotification("msg.soldier.rank.data")
end

function SoldierRankController:reqSoldierRankReward(rewardIndex)
	local cmd = SoldierRankGetReward.create(rewardIndex)
	cmd:send()
end

function SoldierRankController:processRankReward(dict)
	local tbl = dictToLuaTable(dict)

	dump(tbl, "processRankReward", 10)
	if tbl.reward then
		local allRewards = {}
		for k, v in pairs(tbl.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end
end

function SoldierRankController:getSoldierRankData()
	return self.tblProData
end

return SoldierRankController