FourthAnniversaryData = class("FourthAnniversaryData")
local _instance = nil

function FourthAnniversaryData.getInstance()
	if _instance == nil then
		_instance = FourthAnniversaryData.new();
	end
	return _instance;
end

function FourthAnniversaryData:ctor()
	-- 活动倒计时
	self.m_endTime = 0
	self.m_curDay = 1 -- 当前第几天

	-- 签到
	self.m_registerReceived = false -- 是否已签到
	self.m_registerCurTimes = 0 -- 已签到次数
	-- 以下数据读本地配置
	self.m_registerRewardId = "" -- 签到奖品
	self.m_registerMaxTimes = 1 -- 最大（可获取英雄碎片的）签到次数
	self.m_registerHeroId = "" -- 奖励英雄id

	-- 分享
	self.m_shareEndTime = 0 -- 分享奖品刷新倒计时
	self.m_shareCurStage = 1 -- 当前分享的阶段
	self.m_shareReceived = false -- 是否已领取分享奖励
	-- 以下数据读本地配置
	self.m_shareId = "" -- 分享数据表 game_share 的 id
	self.m_shareRewardId = "" -- 分享奖品

	self.m_shareDataURL = "" -- 分享数据的链接

	self.m_startTime = 0 -- 活动开始时间

	-- 点滴历程 配置
	self.m_recordConfig = {}
	local xmlRecordConfig = CCCommonUtilsForLua:getGroupByKey("year_share_info")
	-- dump(xmlRecordConfig, "FourthAnniversaryData:ctor xmlRecordConfig")
	if xmlRecordConfig then
		for k, v in pairs(xmlRecordConfig) do
			table.insert(self.m_recordConfig, {
				date        = tonumber(v.day),
				description = v.description,
				picture     = v.picture,
				rank        = {
					[1] = v.rank_s,
					[2] = v.rank_a,
					[3] = v.rank_b,
					[4] = v.rank_c,
					[5] = v.rank_d
				}
			})
		end
	end
	-- 排序
	if self.m_recordConfig then
		table.sort(self.m_recordConfig, function (data1, data2)
			return tonumber(data1.date) < tonumber(data2.date)
		end)
	end

	-- 点滴历程 数据
	self.m_recordData = {}

	-- 分享 数据
	self.m_shareData = {}
	local xmlShareData = CCCommonUtilsForLua:getGroupByKey("year_share_reward")
	-- dump(xmlShareData, "FourthAnniversaryData:ctor xmlShareData")
	if xmlShareData then
		for k, v in pairs(xmlShareData) do
			table.insert(self.m_shareData, {
				stage = tonumber(v.stage),
				share = v.share
			})
		end
	end
	-- 排序
	if self.m_shareData then
		table.sort(self.m_shareData, function (data1, data2)
			return tonumber(data1.stage) < tonumber(data2.stage)
		end)
	end

	self.m_registerRewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "year_sign", "30437101", "reward_item")
	self.m_registerHeroId   = CCCommonUtilsForLua:call("getPropByIdGroup", "year_sign", "30437101", "hero_id")
	self.m_registerMaxTimes = CCCommonUtilsForLua:call("getPropByIdGroup", "year_sign", "30437101", "reward_herotimes")
end

function FourthAnniversaryData:initData(dict)
	Dprint("FourthAnniversaryData:initData")
	-- dump(dictToLuaTable(dict), "FourthAnniversaryData:initData")

	if dict:objectForKey("m_endSign") then
		self.m_endTime = tonumber(dict:valueForKey("m_endSign"):getCString())
	end
	if dict:objectForKey("m_currentday") then
		self.m_curDay = tonumber(dict:valueForKey("m_currentday"):getCString())
	end
	if dict:objectForKey("m_registerReceived") then
		self.m_registerReceived = dict:valueForKey("m_registerReceived"):getCString() == "1" and true or false
	end
	if dict:objectForKey("m_registerCurTimes") then
		self.m_registerCurTimes = tonumber(dict:valueForKey("m_registerCurTimes"):getCString())
	end
	if dict:objectForKey("m_endTime") then
		self.m_shareEndTime = tonumber(dict:valueForKey("m_endTime"):getCString())
	end
	if dict:objectForKey("curShareStage") then
		self.m_shareCurStage = tonumber(dict:valueForKey("curShareStage"):getCString())
	end
	if dict:objectForKey("m_shareterReceived") then
		self.m_shareReceived = dict:valueForKey("m_shareterReceived"):getCString() == "1" and true or false
	end
	if dict:objectForKey("startTime") then
		self.m_startTime = tonumber(dict:valueForKey("startTime"):getCString())
	end

	for i = 1, #self.m_shareData do
		if self.m_shareData[i].stage == self.m_shareCurStage then
			self.m_shareId = self.m_shareData[i].share
			break
		end
	end
	self.m_shareRewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "game_share", self.m_shareId, "reward")
end

function FourthAnniversaryData:initRecordData(dict)
	Dprint("FourthAnniversaryData:initRecordData")
	local tbl = dictToLuaTable(dict)
	-- dump(tbl, "FourthAnniversaryData:initRecordData", 5)

	self.m_recordData = {}
	if tbl and tbl.dripRecord then
		for k, v in pairs(tbl.dripRecord) do
			table.insert(self.m_recordData, {
				date   = tonumber(v.date),
				title  = tonumber(v.title),
				record = {
					[1] = v.record['1'] or nil,
					[2] = v.record['2'] or nil,
					[3] = v.record['3'] or nil,
					[4] = v.record['4'] or nil,
					[5] = v.record['5'] or nil
				}
			})
		end
	end
	-- 排序
	if self.m_recordData then
		table.sort(self.m_recordData, function (data1, data2)
			return tonumber(data1.date) < tonumber(data2.date)
		end)
	end
	-- dump(self.m_recordData, "FourthAnniversaryData:initRecordData 2", 5)
end

function FourthAnniversaryData:isRegisterActive()
	-- 活动id: 57293
	local isOpen = false
	if CCCommonUtilsForLua:isFunOpenByKey("4year_countdown") then
		local act = ActivityController:call("getActObj", "57293")
		if act then
			local startTime = tonumber(act:getProperty("startTime"))
			local endTime = tonumber(act:getProperty("endTime"))
			local now = tonumber(getTimeStamp())
			if startTime <= now and now < endTime then
				isOpen = true
			end
		end
	end
	return isOpen
end

function FourthAnniversaryData:getActiveLeftTime()
	-- 活动id: 57293
	local leftTime = 0
	if CCCommonUtilsForLua:isFunOpenByKey("4year_countdown") then
		local act = ActivityController:call("getActObj", "57293")
		if act then
			local startTime = tonumber(act:getProperty("startTime"))
			local now = getTimeStamp()
			if now < startTime then
				leftTime = startTime - now
			end
		end
	end
	return leftTime
end

function FourthAnniversaryData:getNumOfCountdownDays()
	local countdownDays = 0
	local leftTime = self.m_startTime / 1000 - getTimeStamp()
	if leftTime > 0 then
		local secondsPerDay = 24 * 60 * 60
		countdownDays = math.modf((leftTime + secondsPerDay - 1) / secondsPerDay)
	end
	return countdownDays
end

function FourthAnniversaryData:getOpenActIndex()
	if self:isRegisterActive() then
		return 1
	end
	-- 做蛋糕
	local isActOpen = require("game.activity.FourthAnniversary.Cake.CakeController").getInstance():isActivityOpen()
	if isActOpen then
		return 2
	end
	-- 许愿池
	local FourthAnniversaryBlessData = require("game.activity.FourthAnniversary.FourthAnniversaryBlessData").getInstance()
	if FourthAnniversaryBlessData:isActiveOpen() then
		return 3
	end
	return -1
end

function FourthAnniversaryData:getActiveStartAndEndTime()
	-- 活动id: 57293
	local startTime = 0
	local endTime = 0
	if CCCommonUtilsForLua:isFunOpenByKey("4year_countdown") then
		local act = ActivityController:call("getActObj", "57293")
		if act then
			startTime = tonumber(act:getProperty("startTime"))
			endTime = tonumber(act:getProperty("endTime"))
		end
	end
	return startTime, endTime
end

return FourthAnniversaryData