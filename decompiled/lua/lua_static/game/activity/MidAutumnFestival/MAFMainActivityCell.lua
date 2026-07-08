local MAFMainActivityCell = class("MAFMainActivityCell", function()
	return cc.Layer:create()
end)

local MAFMainController = require("game.activity.MidAutumnFestival.MAFMainController")

function MAFMainActivityCell:create()
	local view = MAFMainActivityCell.new()
	Drequire("game.activity.MidAutumnFestival.MAFMainActivityCell_ui"):create(view, 0)
	if view:initView(index) then
		return view
	end
end

function MAFMainActivityCell:initView(index)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.isTouchMoving = false

	CCCommonUtilsForLua:call("setButtonSwallowsTouches", self.ui.m_activityBtn, false)

	return true
end

function MAFMainActivityCell:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function MAFMainActivityCell:refreshCell(info, idx)
	self.m_info = info

	self.ui.m_activityTitle:setString(getLang(info.title))
	self.ui.m_activityBtn:setEnabled(not info.isSeleted)
	self.ui.m_divideLine:setVisible(not info.isEnd)
	self:initActivityLeftTime()
end

function MAFMainActivityCell:initActivityLeftTime()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end

	self.m_leftTime = 0
	local now = getTimeStamp()
	local startTime, endTime = MAFMainController.getActivityStartAndEndTime(self.m_info.index)
	if startTime <= now and now < endTime then -- 进行中
		self.m_leftTime = endTime - now
	elseif startTime < endTime and endTime <= now then -- 已结束
		self.ui.m_activityTips:setString(getLang("4249604"))
	else -- 未开启或者没有数据
		local langId = self.m_info.tips or "4249603"
		self.ui.m_activityTips:setString(getLang(langId))
	end

	if self.m_leftTime > 0 then
		self:onEnterFrame(0)
		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
		end
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:onEnterFrame(dt)
		end, 1, false))
	end
end

function MAFMainActivityCell:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.ui.m_activityTips:setString(CC_SECTOA(self.m_leftTime))
	end
	if self.m_leftTime <= 0 then
		self:initActivityLeftTime()
	end
end

function MAFMainActivityCell:onTouchBegan(x, y)
	self.isTouchMoving = false
	if isTouchInside(self.ui.m_activityBtn, x, y) then
		self.m_touchPoint = ccp(x, y)
		return true
	end
	return false
end

function MAFMainActivityCell:onTouchMoved(x, y)
	if ccpSquareDistance(ccp(x, y), self.m_touchPoint) > 100 then
		self.isTouchMoving = true
	end
end

function MAFMainActivityCell:onClickActivityBtn()
	if self.isTouchMoving then
		self.isTouchMoving = false
	elseif MAFMainController.isActivityOpenByIndex(self.m_info.index) then
		if self.m_info.callback and type(self.m_info.callback) == "function" then
			self.m_info.callback()
		end
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
	end
end

return MAFMainActivityCell