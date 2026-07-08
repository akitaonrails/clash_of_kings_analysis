local FestivalActivitiesMainCell = class("FestivalActivitiesMainCell", function()
	return cc.Layer:create()
end)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesMainCell_ui"
local default_max_title_witdh = 176
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesMainCell_v2_ui"
end

function FestivalActivitiesMainCell:ctor(ccb_ui, max_title_witdh)
	local ccb_ui = ccb_ui or default_ccb_ui
	self.m_maxTitleWitdh = max_title_witdh or default_max_title_witdh
	Drequire(ccb_ui):create(self, 0)
end

function FestivalActivitiesMainCell:create()
	local view = FestivalActivitiesMainCell.new(default_ccb_ui, default_max_title_witdh)
	if view:initView() then
		return view
	end
end

function FestivalActivitiesMainCell:initView()
	self.m_maxTitleWitdh = self:getContentSize().width - 4
	self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	return true
end

function FestivalActivitiesMainCell:onEnter( )
	self:onEnterFrame(0)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.m_info.actId then
			self:updateRedDot()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
	self:updateRedDot()
end

function FestivalActivitiesMainCell:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
end

function FestivalActivitiesMainCell:refreshCell(info, idx)
	self.m_info = info
	self.ui.m_activityTitle:setString(getLang(info.title))

	-- 调整字号以适配标题框
	local fontsize = 20 + 1
	repeat
		fontsize = fontsize - 1
		self.ui.m_activityTitle:setSystemFontSize(fontsize)
	until(self.ui.m_activityTitle:getContentSize().width <= self.m_maxTitleWitdh or fontsize <= 10)

	local beSelected = self.m_info.selectCb(self)
	self.ui.m_selectSp:setVisible(beSelected)
	self:initActivityLeftTime()
	self:updateRedDot()
end

function FestivalActivitiesMainCell:getActId()
	return self.m_info.actId
end

function FestivalActivitiesMainCell:getActType()
	return self.m_info.actType
end

function FestivalActivitiesMainCell:select( ... )
	self.ui.m_selectSp:setVisible(true)
end

function FestivalActivitiesMainCell:unSelect( ... )
	self.ui.m_selectSp:setVisible(false)
end

function FestivalActivitiesMainCell:initActivityLeftTime()
	self.m_leftTime = 0
	if self.festivalCtl:isActivityFunOpenById(self.m_info.actId) then
		local now = getWorldTime()
		local startTime, endTime = self.festivalCtl:getActivityStartAndEndTime(self.m_info.actId)
		if startTime <= now and now < endTime then -- 进行中
			self.m_leftTime = endTime - now
		elseif startTime < endTime and endTime <= now then -- 已结束
			self.ui.m_activityTips:setString(getLang("4249604"))
		else -- 未开始或者没有数据
			local langId = self.m_info.date or "4249603"
			self.ui.m_activityTips:setString(getLang(langId))
		end
	else -- 未开启
		self.ui.m_activityTips:setString(getLang("4249603"))
	end
end

function FestivalActivitiesMainCell:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.ui.m_activityTips:setString(CC_SECTOA(self.m_leftTime))
	end
	if self.m_leftTime <= 0 then
		self:initActivityLeftTime()
	end
end

function FestivalActivitiesMainCell:updateRedDot()
	local redDotNum = 0
	-- 获取 红点 数量
	local activityType = self.festivalCtl:getActivityTypeById(self.m_info.actId)
	local festivalCmdHelper = require("game.FestivalActivities.FestivalActivitiesCommandHelper")
	local activityCtl = festivalCmdHelper:getActivityControllerByType(activityType)
    if self.festivalCtl:isActivityOpenById(self.m_info.actId) and activityCtl and activityCtl.getRedDotNum  then
		redDotNum = activityCtl:getRedDotNum(self.m_info.actId, activityType)
	end
	-- 更新 UI
	if redDotNum > 0 then
		self.ui.m_redDotNode:setVisible(true)
		self.ui.m_redDotLabel:setString(tostring(redDotNum))
	else
		self.ui.m_redDotNode:setVisible(false)
	end
end

return FestivalActivitiesMainCell
