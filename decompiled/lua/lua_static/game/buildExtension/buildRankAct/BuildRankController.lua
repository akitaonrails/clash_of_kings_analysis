local BuildRankController = class("BuildRankController")

-- 请求城建排行榜信息
local ReqBuildRankGetData = class("ReqBuildRankGetData", LuaCommandBase)
function ReqBuildRankGetData.create()
	local ret = ReqBuildRankGetData.new()
	ret:initWithName("buidlingextension.process")
	return ret
end

function ReqBuildRankGetData:handleReceive(dict)
	local flag, params = self:parseMsg(dict, false)
	Dprint("ReqBuildRankGetData:handleReceive | parse flag = ", flag)
	if type(flag) == "boolean" then
		return flag
	end
	BuildRankController.getInstance():processHeroRecruitRankData(params)
end

-- 请求进度条奖励
local BuildRankGetReward = class("BuildRankGetReward", LuaCommandBase)
function BuildRankGetReward.create(rwdIndex)
	local ret = BuildRankGetReward.new()
	ret:initWithName("buidlingextension.reward")
	ret:putParam("id", CCString:create(rwdIndex))
	return ret
end

function BuildRankGetReward:handleReceive(dict)
	local flag, params = self:parseMsg(dict, false)
	Dprint("BuildRankGetReward:handleReceive | parse flag = ", flag)
	if type(flag) == "boolean" then
		return flag
	end
	BuildRankController.getInstance():processBuildRankReward(params)
end

local BuildRankInstance = BuildRankInstance or nil
function BuildRankController.getInstance()
	if BuildRankInstance == nil then
		BuildRankInstance = BuildRankController.new()
	end
	return BuildRankInstance
end

function BuildRankController:ctor()
	self.m_curHeroReruitPoints     = 0 -- 当期招募积分
	self.m_totalHeroReruitPoints     = 0 -- 累计招募积分
	self.m_myRankNum      = 0 -- 我的排名
	self.pic_id_1 = "" -- 当前期全服奖励ID
	self.pic_id_2 = "" -- 当前期本服奖励ID
	self.m_normalRecruitPoint = 0 -- 普通招募分数
	self.m_highRecruitPoist = 0 -- 高级招募分数
	self.maxPro = 0
	self.curPro = 0
	self.tblProData = {}
	self.m_curPhase = 0 -- 当前期
	self.m_phaseStartTime = 0 --当前期起始时间
    self.m_phaseEndTime = 0 -- 当前期结束时间
    self.reconstruction_num = {}
end

function BuildRankController:requestBuildRankData()
	local cmd = ReqBuildRankGetData.create()
	cmd:send()
end

function BuildRankController:processHeroRecruitRankData(dict)
	local tbl = dictToLuaTable(dict)
	-- dump(tbl, "hxq BuildRankController", 10)

	self.m_curHeroReruitPoints = tonumber(tbl.now_score)
	self.m_totalHeroReruitPoints = tonumber(tbl.score)
	self.m_myRankNum  = tonumber(tbl.myRankNum)
	self.pic_id_1 = tostring(tbl.pic_id_1) 
	self.pic_id_2 = tostring(tbl.pic_id_2) 
	self.m_normalRecruitPoint = tonumber(tbl.normal_point)
	self.m_highRecruitPoist = tonumber(tbl.advance_point)
	self.maxPro = tonumber(tbl.total_score)
    self.curPro = tonumber(tbl.score)
    self.reconstruction_num = tbl.reconstruction_num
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
				self:reqBuildRankReward(data[i].rewardIndex)
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	self.tblProData = data

	CCSafeNotificationCenter:postNotification("MSG_BUILD_RANK_DATA")
end

function BuildRankController:reqBuildRankReward(rewardIndex)
	local cmd = BuildRankGetReward.create(rewardIndex)
	cmd:send()
end

function BuildRankController:processBuildRankReward(dict)
	local tbl = dictToLuaTable(dict)

	dump(tbl, "processBuildRankReward", 10)
	if tbl.reward then
		local allRewards = {}
		for k, v in pairs(tbl.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end
end

function BuildRankController:getBuildRankData()
	return self.tblProData
end

return BuildRankController