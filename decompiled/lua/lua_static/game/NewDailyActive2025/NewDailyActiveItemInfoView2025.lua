local NewDailyActiveItemInfoView2025 = class("NewDailyActiveItemInfoView2025",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveItemInfoView2025.__index = NewDailyActiveItemInfoView2025

function NewDailyActiveItemInfoView2025:create(itemId)
	local view = NewDailyActiveItemInfoView2025.new()
	if view:initView(itemId) then return view end
end

function NewDailyActiveItemInfoView2025:ctor()
    self.ctrl = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()
end

function NewDailyActiveItemInfoView2025:initView(itemId)
	if self:init(true, 0) then
		self:setHDPanelFlag(true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "NewDailyActiveItemInfoViewV2.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)
		self:addChild(node)
		registerNodeEventHandler(self)
		self:setContentSize(getWinSize())

		if CCCommonUtilsForLua:isIosAndroidPad() then
			self.m_mainNode:setScale(2)
		end

		self.m_itemId = itemId
		local info = self.ctrl.m_itemInfo[self.m_itemId]

		self.m_titleTTF:setString(getLang(info.name))
		self.m_descripTTF:setString(getLang(info.desc))

		local target = info.target
		local totalTimes = info.totalTimes
		local desc2 = info.desc2

		local infoTTFstr = getLang(target, tostring(totalTimes))
		local totalNum = info.totalNum
		if desc2 == "1" then
			local total = totalNum * totalTimes
			infoTTFstr = getLang(target, tostring(total), tostring(totalNum))
		elseif desc2 == "2" then
			infoTTFstr = getLang(target, tostring(totalNum))
		end

		self.m_infoTTF1:setString(infoTTFstr)

		local times = info.times
		local point = tonumber(info.point)
		self:createDesc(self.m_lbGet,"133252",tostring(times),tostring(totalTimes))
		self:createDesc(self.m_lbComplete,"133253",tostring(point * times),tostring(point * totalTimes))

		CCCommonUtilsForLua:setButtonTitle(self.m_goBtn, getLang("108531"))
		self.m_goBtn:setEnabled(true)
		if (self.m_itemId == "5000004") then self.m_goBtn:setVisible(false) end

		local frame = CCLoadSprite:call("loadResource", info.icon)
		self.m_infoImg:setSpriteFrame(frame)
		CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_infoImg, 240, true)

		local touchLayer = cc.Layer:create()
		self:addChild(touchLayer)

		local function touchHandle( eventType, x, y )
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
			
			else
				self:onTouchEnded(x, y)
			end
		end
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)

		CCCommonUtilsForLua:setButtonTitle(self.m_oneBtn, getLang("4249111"))

		if info.hasComplete then
			self.m_oneBtn:setEnabled(false)
		else
			self.m_oneBtn:setEnabled(true)
		end

		return true
	end

	return false
end

function NewDailyActiveItemInfoView2025:createDesc(node,didStr,curNum,targetNum)
	local textFomat1 = "<s 20><c aaa8a8ff>"
	local textFomat2 = "<c f6e89aff>"
	local str = getLang(didStr, curNum, targetNum)
	local text = textFomat1..getLang(didStr,textFomat2..curNum, targetNum)
	local tempLb = cc.Label:createWithSystemFont(str, "Helvetica", 20)
	local width = tempLb:getContentSize().width
	width = width > 500 and 500 or width +10
	local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
	node:removeAllChildren()
	node:addChild(contentLabel)
end

function NewDailyActiveItemInfoView2025:onGoClick(pSender, pCCControlEvent)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removeAllPopupView")
	self.ctrl:goActTarget(self.m_itemId)
end

function NewDailyActiveItemInfoView2025:onEnter()
	local function callback1(pObj) self:onCompleteDailyTaskDirectlySuccess(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, 'MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS_2025')
end

function NewDailyActiveItemInfoView2025:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS_2025')
end

function NewDailyActiveItemInfoView2025:onCleanup()

end

function NewDailyActiveItemInfoView2025:onCompleteDailyTaskDirectlySuccess(dict)
	CCSafeNotificationCenter:call("postNotification", 'DAILYQEUST_INIT_2025')
	PopupViewController:call("removePopupView", self)
end

function NewDailyActiveItemInfoView2025:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function NewDailyActiveItemInfoView2025:onTouchEnded(x, y)
	if (not isTouchInside(self.m_touchNode, x, y) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20)) then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		PopupViewController:call("removePopupView", self)
	end
end

function NewDailyActiveItemInfoView2025:onCloseButtonClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removePopupView", self)
end

function NewDailyActiveItemInfoView2025:onOneClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.NewDailyActive2025.NewDailyActiveQuicklyDetailView2025"):create(self.m_itemId)
	PopupViewController:call("addPopupView", view)
end

return NewDailyActiveItemInfoView2025