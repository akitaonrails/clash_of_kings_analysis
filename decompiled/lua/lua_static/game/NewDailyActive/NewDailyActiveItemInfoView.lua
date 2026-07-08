local DAILYQEUST_INIT = "DAILYQEUST_INIT"
local MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS = "msg_completedailytaskdirectly_success"

local NewDailyActiveItemInfoView = class("NewDailyActiveItemInfoView",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveItemInfoView.__index = NewDailyActiveItemInfoView

function NewDailyActiveItemInfoView:create(itemId)
	local view = NewDailyActiveItemInfoView.new()
	if (view:initView(itemId)) then
		return view
	end
end

function NewDailyActiveItemInfoView:initView(itemId)
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "NewDailyActiveItemInfoView.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
	        if event == "enter" then
	            self:onEnter()
	        elseif event == "exit" then
	            self:onExit()
	        elseif event == "cleanup" then
	            self:onCleanup()
	        end
	    end

	    node:registerScriptHandler(onNodeEvent)
		self:addChild(node)

		local winSize = getWinSize()
		self:setContentSize(winSize)

		if CCCommonUtilsForLua:isIosAndroidPad() then
			self.m_mainNode:setScale(2)
		end

		self.m_itemId = itemId

		--todo DailyActiveController property m_itemInfo
		local itemInfo = DailyActiveController:call("shared"):getProperty("m_itemInfo")
		local info = itemInfo[self.m_itemId]
		local name = info:getProperty("name")
		local desc = info:getProperty("desc")

		self.m_titleTTF:setString(name)
		self.m_descripTTF:setString(getLang(desc))

		local target = info:getProperty("target")
		local totalTimes = info:getProperty("totalTimes")
		local desc2 = info:getProperty("desc2")

		local infoTTFstr = getLang(target, tostring(totalTimes))
		local totalNum = info:getProperty("totalNum")
		if (desc2 == 1) then
			local total = totalNum * totalTimes
			infoTTFstr = getLang(target, tostring(total), tostring(totalNum))
		elseif (desc2 == 2) then
			infoTTFstr = getLang(target, tostring(totalNum))
		end

		self.m_infoTTF1:setString(infoTTFstr)

		local times = info:getProperty("times")
		local a = tostring(times) .. "/" .. tostring(totalTimes)
		local achieve = getLang("133252", tostring(times), tostring(totalTimes))
		self.m_infoTTF11:setString(achieve)

		local point = info:getProperty("point")
		local str = getLang("133253", tostring(point * times), tostring(point * totalTimes))
		self.m_jinduTTF:setString(str)

		CCCommonUtilsForLua:setButtonTitle(self.m_goBtn, getLang("108531"))
		self.m_goBtn:setEnabled(true)
		if (self.m_itemId == "5000004") then self.m_goBtn:setVisible(false) end

		local icon = info:getProperty("icon")
		local frame = CCLoadSprite:call("loadResource", icon)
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

		if info:getProperty("hasComplete") then
			self.m_oneBtn:setEnabled(false)
		else
			self.m_oneBtn:setEnabled(true)
		end

		return true
	end

	return false
end

function NewDailyActiveItemInfoView:onGoClick(pSender, pCCControlEvent)
	local itemId = self.m_itemId
	PopupViewController:call("removeAllPopupView")
	DailyActiveController:call("goActTarget", itemId)
end

function NewDailyActiveItemInfoView:onEnter()
	local function callback1(pObj) self:onCompleteDailyTaskDirectlySuccess(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS)
end

function NewDailyActiveItemInfoView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS)
end

function NewDailyActiveItemInfoView:onCleanup()

end

function NewDailyActiveItemInfoView:onCompleteDailyTaskDirectlySuccess(dict)
	CCSafeNotificationCenter:call("postNotification", DAILYQEUST_INIT)
	PopupViewController:call("removePopupView", self)
end

function NewDailyActiveItemInfoView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function NewDailyActiveItemInfoView:onTouchEnded(x, y)
	if (not isTouchInside(self.m_touchNode, x, y) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20)) then
		PopupViewController:call("removePopupView", self)
	end
end

function NewDailyActiveItemInfoView:onCloseButtonClick()
	PopupViewController:call("removePopupView", self)
end

function NewDailyActiveItemInfoView:onOneClick()
	local view = Drequire("game.NewDailyActive.NewDailyActiveQuicklyDetailView"):create(self.m_itemId)
	PopupViewController:call("addPopupView", view)
end

return NewDailyActiveItemInfoView