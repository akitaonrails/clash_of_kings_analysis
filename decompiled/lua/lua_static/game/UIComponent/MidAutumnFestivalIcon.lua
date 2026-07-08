local MidAutumnFestivalIcon = class("MidAutumnFestivalIcon",
	function() return cc.Node:create() end
)

local MAFMainController = require("game.activity.MidAutumnFestival.MAFMainController")

function MidAutumnFestivalIcon.create(nodeSize, contentSize)
	local view = MidAutumnFestivalIcon.new()
	CCLoadSprite:call("loadDynamicResourceByName", "MidAutumnFestival_face")
	if view:initView(nodeSize, contentSize) then
		return view
	end
end

function MidAutumnFestivalIcon:initView(nodeSize, contentSize)
	self:setContentSize(nodeSize)

	local icon = nil
	local sf = CCLoadSprite:call("getSF", "BG_moon_icon.png")
	if sf then
		icon = CCLoadSprite:createSprite("BG_moon_icon.png")
	else
		icon = CCLoadSprite:createSprite("new_iconBg.png")
		icon:setScale(0.8)
	end
	if icon then
		icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
		self:addChild(icon)
	end

	self.m_redTip = CCLoadSprite:createSprite("unlock_tipPt.png")
	self.m_redTip:setPosition(cc.p(nodeSize.width*0.8, nodeSize.width*0.8))
	self.m_redTip:setScale(0.7)
	self:addChild(self.m_redTip)

	self:refresh()

	return true
end

function MidAutumnFestivalIcon:onEnter()
	local function callback() self:refresh() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.activity.init")
	local function callback2() self:refresh() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_MID_AUTUMN_FESTIVAL_TIPS_UPDATE")
end

function MidAutumnFestivalIcon:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg.activity.init")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_MID_AUTUMN_FESTIVAL_TIPS_UPDATE")
end

function MidAutumnFestivalIcon:refresh()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end

	-- leftTime 在活动未开启时，是活动开启倒计时，在活动开启后则是提示红点的更新倒计时
	local leftTime = 0
	if MAFMainController.isActivityOpen() then
		self:setVisible(true)
		local addNum, leftTime0 = MAFMainController.getActivityAddNumAndleftTime()
		self.m_redTip:setVisible(addNum > 0)
		leftTime = leftTime0
	else
		self:setVisible(false)
		leftTime = MAFMainController.getActivityLeftTime(MAFActivity.JadeRabbit)
	end
	if leftTime > 0 then
		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
		end
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:refresh()
		end, leftTime, false))
	end
end

function MidAutumnFestivalIcon:touchEvent()
	if MAFMainController.isActivityOpen() then
		local view = Drequire("game.activity.MidAutumnFestival.MAFMainView"):create()
		PopupViewController:addPopupView(view)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
		self:refresh()
	end
end

return MidAutumnFestivalIcon
