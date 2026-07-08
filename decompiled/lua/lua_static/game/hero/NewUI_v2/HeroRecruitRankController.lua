local HeroRecruitRankController = class("HeroRecruitRankController")

-- 请求招募之神信息
local HeroRecruitRankGetData = class("HeroRecruitRankGetData", LuaCommandBase)
function HeroRecruitRankGetData.create()
	local ret = HeroRecruitRankGetData.new()
	ret:initWithName("heroRecruit.info")
	return ret
end

function HeroRecruitRankGetData:handleReceive(dict)
	local flag, params = self:parseMsg(dict, false)
	Dprint("HeroRecruitRankGetData:handleReceive | parse flag = ", flag)
	if type(flag) == "boolean" then
		return flag
	end
	HeroRecruitRankController.getInstance():processHeroRecruitRankData(params)
end

-- 请求招募之神奖励
local HeroRecruitRankGetReward = class("HeroRecruitRankGetReward", LuaCommandBase)
function HeroRecruitRankGetReward.create(rwdIndex)
	local ret = HeroRecruitRankGetReward.new()
	ret:initWithName("heroRecruit.reward")
	ret:putParam("target_id", CCString:create(rwdIndex))
	return ret
end

function HeroRecruitRankGetReward:handleReceive(dict)
	local flag, params = self:parseMsg(dict, false)
	Dprint("HeroRecruitRankGetReward:handleReceive | parse flag = ", flag)
	if type(flag) == "boolean" then
		return flag
	end
	HeroRecruitRankController.getInstance():processHeroRecruitRankReward(params)
end

-- 请求周期排行
local HeroRecruitPhaseRank= class("HeroRecruitPhaseRank", LuaCommandBase)
function HeroRecruitPhaseRank.create(phase)
	local ret = HeroRecruitPhaseRank.new()
	ret:initWithName("heroRecruit.history")
	ret:putParam("phase", CCInteger:create(phase))
	return ret
end

function HeroRecruitPhaseRank:handleReceive(dict)
	local flag, params = self:parseMsg(dict, true)
	Dprint("HeroRecruitPhaseRank:handleReceive | parse flag = ", flag)
	if type(flag) == "boolean" then
		return flag
	else
		HeroRecruitRankController.getInstance():processHeroRecruitPhaseRank(params)
		local arca = require("game.command.AllRankCommandAux")
		return arca:playerHandleReceive(self, dict, "serverRanking")
	end
end

local HeroRecruitRankInstance = HeroRecruitRankInstance or nil
function HeroRecruitRankController.getInstance()
	if HeroRecruitRankInstance == nil then
		HeroRecruitRankInstance = HeroRecruitRankController.new()
	end
	return HeroRecruitRankInstance
end

function HeroRecruitRankController:ctor()
	self.m_curHeroReruitPoints     = 0 -- 当期招募积分
	self.m_totalHeroReruitPoints     = 0 -- 累计招募积分
	self.m_myRankNum      = 0 -- 我的排名
	self.m_allRankNum = 0 -- 全服排名
	self.m_endResultTime = 0 --结算时的时间戳
	self.m_lastHeroReruitPoints = 0 -- 5000名的分数
	self.pic_id_1 = "" -- 当前期全服奖励ID
	self.pic_id_2 = "" -- 当前期本服奖励ID
	self.m_phase = 0 -- 当前期数
	self.m_normalRecruitPoint = 0 -- 普通招募分数
	self.m_highRecruitPoist = 0 -- 高级招募分数
	self.maxPro = 0
	self.curPro = 0
	self.tblProData = {}
	self.m_curPhase = 0 -- 当前期
	self.m_phaseStartTime = 0 --当前期起始时间
	self.m_phaseEndTime = 0 -- 当前期结束时间
end

function HeroRecruitRankController:requestHeroRecruitRankData()
	local cmd = HeroRecruitRankGetData.create()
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
function HeroRecruitRankController:processHeroRecruitRankData(dict)
	local tbl = dictToLuaTable(dict)
	dump(tbl, "HeroRecruitRankController", 10)

	self.m_curHeroReruitPoints = tonumber(tbl.now_score)
	self.m_totalHeroReruitPoints = tonumber(tbl.score)
	self.m_myRankNum  = tonumber(tbl.myRankNum)
	self.m_allRankNum = tonumber(tbl.allRankNum) or 0
	self.m_endResultTime = tonumber(tbl.endTime) or 0
	self.m_lastHeroReruitPoints = tonumber(tbl.last_score) or 0

	self.pic_id_1 = tostring(tbl.pic_id_1) 
	self.pic_id_2 = tostring(tbl.pic_id_2) 
	self.m_phase = tostring(tbl.phase) 
	self.m_normalRecruitPoint = tonumber(tbl.normal_point)
	self.m_highRecruitPoist = tonumber(tbl.advance_point)
	self.maxPro = tonumber(tbl.total_score)
	self.curPro = tonumber(tbl.score)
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
				self:requestHeroRecruitRankReward(data[i].rewardIndex)
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	self.tblProData = data

	CCSafeNotificationCenter:postNotification("MSG_HERORECRUIT_RANK_DATA")
end

function HeroRecruitRankController:getRewardScore(  )
	-- 获取离获得赵云的积分数
	return self.m_lastHeroReruitPoints-self.m_curHeroReruitPoints
end

function HeroRecruitRankController:requestHeroRecruitRankReward(rewardIndex)
	local cmd = HeroRecruitRankGetReward.create(rewardIndex)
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
function HeroRecruitRankController:processHeroRecruitRankReward(dict)
	local tbl = dictToLuaTable(dict)

	dump(tbl, "processHeroRecruitRankReward", 10)
	if tbl.reward then
		local allRewards = {}
		for k, v in pairs(tbl.reward) do
			allRewards[#allRewards + 1] = v
		end
		createTableFlyReward(allRewards)
	end
end

function HeroRecruitRankController:getHeroRecruitRankData()
	return self.tblProData
end

function HeroRecruitRankController:requestHeroRecruitPhaseRankData(phase)
	local cmd = HeroRecruitPhaseRank.create(phase)
	cmd:send()
end

function HeroRecruitRankController:getPosterPic()
	local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "general_rank", self.pic_id_1, "pic")
	return pic .. ".png"
end

function HeroRecruitRankController:processHeroRecruitPhaseRank(dict)
	local tbl = dictToLuaTable(dict)

	dump(tbl, "processHeroRecruitPhaseRank", 10)
	self.m_curPhase = tonumber(tbl.phase)
	self.m_phaseStartTime = tonumber(tbl.start_time)
	self.m_phaseEndTime = tonumber(tbl.end_time)
end

return HeroRecruitRankController