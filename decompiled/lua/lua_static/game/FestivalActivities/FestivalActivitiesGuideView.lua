local FestivalActivitiesGuideView = class("FestivalActivitiesGuideView", PopupBaseView)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesGuideView_ui"

function FestivalActivitiesGuideView:ctor(ccb_ui, infoTbl, callback)
	local ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self:initBase(infoTbl, callback)
end

function FestivalActivitiesGuideView:create(infoTbl, callback)
	local view = FestivalActivitiesGuideView.new(default_ccb_ui, infoTbl, callback)
	if view:initView() then
		return view
	end
end

function FestivalActivitiesGuideView:initBase(infoTbl, callback)
	self.m_infoTbl = infoTbl or {}
	self.m_callback = callback

	self.m_clickCount = 1
	self.ui.m_msgLabel:setString(getLang(self.m_infoTbl[self.m_clickCount] or ""))
	self.m_isActionRunning = false

	self.touchLayer = cc.Layer:create()
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			return self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)
	self:addChild(self.touchLayer)
end

function FestivalActivitiesGuideView:onEnter()
	self.ui.m_msgLabel:stopAllActions()
	self.m_isActionRunning = true
	self.ui.m_msgLabel:setOpacity(0)
	local fadeIn = cc.FadeIn:create(0.4)
	local function callback()
		self.m_isActionRunning = false
	end
	local callFunc = cc.CallFunc:create(callback)
	local seq = cc.Sequence:create(fadeIn, callFunc)
	self.ui.m_msgLabel:runAction(seq)
end

function FestivalActivitiesGuideView:initView()
	self.ui.m_nameLabel:setString(getLang("168536"))
	return true
end

function FestivalActivitiesGuideView:onTouchBegan(x, y)
	return not self.m_isActionRunning
end

function FestivalActivitiesGuideView:onTouchEnded(x, y)
	self.m_clickCount = self.m_clickCount + 1
	if self.m_clickCount <= #self.m_infoTbl then
		self.ui.m_msgLabel:stopAllActions()
		self.m_isActionRunning = true
		local fadeOut = cc.FadeOut:create(0.4)
		local function callback1()
			self.ui.m_msgLabel:setString(getLang(self.m_infoTbl[self.m_clickCount]))
		end
		local callFunc1 = cc.CallFunc:create(callback1)
		local fadeIn = cc.FadeIn:create(0.4)
		local function callback2()
			self.m_isActionRunning = false
		end
		local callFunc2 = cc.CallFunc:create(callback2)
		local seq = cc.Sequence:create(fadeOut, callFunc1, fadeIn, callFunc2)
		self.ui.m_msgLabel:runAction(seq)
	else
		self.m_isActionRunning = true
		local fadeOut = cc.FadeOut:create(0.4)
		local function callback()
			self:call("closeSelf")
			if self.m_callback then
				self.m_callback()
			end
		end
		local callFunc = cc.CallFunc:create(callback)
		local seq = cc.Sequence:create(fadeOut, callFunc)
		self.ui.m_msgLabel:runAction(seq)
	end
end

return FestivalActivitiesGuideView