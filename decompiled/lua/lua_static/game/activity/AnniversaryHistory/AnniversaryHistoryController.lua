local AnniversaryHistoryBaseCmd = class("AnniversaryHistoryBaseCmd", LuaCommandBase)
function AnniversaryHistoryBaseCmd:ctor(actId, requestId, callback)
	AnniversaryHistoryBaseCmd.super.ctor(self, "festivalview."..requestId)
	
	-- self:putParam("M__REQUEST_ID__H", CCString:create(requestId))
	self:putParam("activityId", CCString:create(tostring(actId)))
	self.cb = callback
end

function AnniversaryHistoryBaseCmd:handleReceive (dict)
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	if self.cb then
		self.cb(tbl)
	end
	return true
end

---------------------------------------------------------------------------
local AnniversaryHistoryGetSignDataCmd = class("AnniversaryHistoryGetSignDataCmd", AnniversaryHistoryBaseCmd)

function AnniversaryHistoryGetSignDataCmd:ctor(actId, callback)
	self.super.ctor(self, actId, "data", callback)
end
---------------------------------------------------------------------------
local AnniversaryHistoryDoSign = class("AnniversaryHistoryDoSign", AnniversaryHistoryBaseCmd)
function AnniversaryHistoryDoSign:ctor(actId, callback)
	self.super.ctor(self, actId, "reward", callback)
end
---------------------------------------------------------------------------
local AnniversaryHistoryGetShareDataCmd = class("AnniversaryHistoryGetShareDataCmd", AnniversaryHistoryBaseCmd)
function AnniversaryHistoryGetShareDataCmd:ctor(actId, callback)
	self.super.ctor(self, actId, "data1", callback)
end
---------------------------------------------------------------------------
local AnniversaryHistoryDoGetProgressRewardCmd = class("AnniversaryHistoryDoGetProgressRewardCmd", AnniversaryHistoryBaseCmd)
function AnniversaryHistoryDoGetProgressRewardCmd:ctor(actId, days, callback)
	self.super.ctor(self, actId, "reward1", callback)
	self:putParam("count", CCInteger:create(tonumber(days)))
end
---------------------------------------------------------------------------
local AnniversaryHistoryDoShareCmd = class("AnniversaryHistoryDoShareCmd", AnniversaryHistoryBaseCmd)
function AnniversaryHistoryDoShareCmd:ctor(actId, callback)
	self.super.ctor(self, actId, "share", callback)
end
-------------------------------------cmd end--------------------------------------

local AnniversaryHistoryController = class("AnniversaryHistoryController")

function AnniversaryHistoryController:ctor(actId)
	self.actId = actId
	-- self:loadConfig()
end

function AnniversaryHistoryController:getActId()
	return self.actId
end

function AnniversaryHistoryController:loadConfig()
	self.daysConfig = {}
	local xmlRecordConfig = CCCommonUtilsForLua:getGroupByKey("five_year_share_info")
	if xmlRecordConfig then
		for k, v in pairs(xmlRecordConfig) do
			self.daysConfig[tonumber(v.day)] = {
				date        = tonumber(v.day),
				title 		= v.title,
				description = v.description,
				picture     = v.picture,
				rank        = {
					[1] = v.rank_s,
					[2] = v.rank_a,
					[3] = v.rank_b,
					[4] = v.rank_c,
					[5] = v.rank_d
				}
			}
		end
	end

	self.shareId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	
end

function AnniversaryHistoryController:requestGetSignData(callback)
	AnniversaryHistoryGetSignDataCmd.new(self:getActId(), function(data)
		self.signData = data
		callback(data)
	end):send()
end

function AnniversaryHistoryController:requestDoSign(callback)
	AnniversaryHistoryDoSign.new(self:getActId(), callback):send()
end

function AnniversaryHistoryController:requestGetShareData()
	AnniversaryHistoryGetShareDataCmd.new(self:getActId(), function(data)
		self.shareData = data
		XEvtTimer:post("AnniversaryHistoryView.refreshView", data)
	end):send()
end

function AnniversaryHistoryController:requestDoShare(callback)
	AnniversaryHistoryDoShareCmd.new(self:getActId(), callback):send()
end

function AnniversaryHistoryController:requestDoGetProgressRewards(days, callback)
	AnniversaryHistoryDoGetProgressRewardCmd.new(self:getActId(), days, callback):send()
end

function AnniversaryHistoryController:getUserGrade(day, val)
	if self.daysConfig and self.daysConfig[day] and self.daysConfig[day].rank and self.daysConfig[day].rank[tonumber(val)] then
		return getLang(self.daysConfig[day].rank[tonumber(val)])
	end
	return ""
end

-- function AnniversaryHistoryController:getDayDataAndConfig(day)
-- 	local data
-- 	-- if self.shareData and self.shareData
-- 	-- TODO:
-- 	local config = self.daysConfig[tonumber(data)]

-- 	return data, config
-- end

function AnniversaryHistoryController:getShareId()
	return self.shareId
end

function AnniversaryHistoryController:getShareRewardId()
	if self.shareData then
		return self.shareData.awardId
	end
end

function AnniversaryHistoryController:setShareSuccess()
	if self.shareData then
		self.shareData.state = 1
	end
end

function AnniversaryHistoryController:getShareState()
	if self.shareData then
		return tonumber(self.shareData.state) or 0
	else
		return 0
	end
end

function AnniversaryHistoryController:getDay()
	if self.shareData then
		return self.shareData.day
	end
end

function AnniversaryHistoryController:getShareEndAt()
	if self.shareData then
		return tonumber(self.shareData.time)
	end
end

function AnniversaryHistoryController:getSignState()
	if self.signData then
		return tonumber(self.signData.state)
	end
end

function AnniversaryHistoryController:getHistoryRecordParams()
	-- self.viewSize = params.viewSize
	-- self.m_recordCount = params.recordCount
	-- self.onDoShare = params.onDoShare
	-- self.recordConfigMap = params.recordConfigMap
	-- self.recordDataMap = params.recordDataMap

	local params
	if self.shareData then
		params = {}
		params.recordCount = math.min(#self.daysConfig, tonumber(self.shareData.day))
		params.onDoShare = function()
			-- self:requestDoShare()
			local view = Drequire("game.CommonPopup.CommonShareView"):create(1, self:getShareId(), nil, nil, "FestivalActivities_" .. self:getActId())
			if view and view:hasAnyShareChannel() then
				PopupViewController:addPopupView(view)
			end
		end
		params.recordConfigMap = self.daysConfig
		params.recordDataMap = {}
		for _, v in pairs(self.shareData.infos or {}) do
			local one = {
				day = v.day, 
				title = v.evaluation,
				record = string.split(v.value or "", ","),
			}
			if tonumber(v.day) == 1 and #one.record > 0 then -- 特殊处理第一天的注册日期
				local ts = tonumber(one.record[1])
				one.record[1] = getDateTime(ts,"%Y-%m-%d %H:%M:%S")
			end
			params.recordDataMap[tonumber(v.day)] = one
		end
	end

	return params
end


return AnniversaryHistoryController