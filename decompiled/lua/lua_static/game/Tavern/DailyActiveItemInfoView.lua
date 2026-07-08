local DailyActiveItemInfoView = class("DailyActiveItemInfoView",
	function() 
		return PopupBaseView:create() 
	end
)
DailyActiveItemInfoView.__index = DailyActiveItemInfoView

function DailyActiveItemInfoView:create(itemId)
	local view = DailyActiveItemInfoView.new()
	if (view:initView(itemId)) then
		return view
	end
end

function DailyActiveItemInfoView:initView(itemId)
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "DailyActiveItemInfoView_lua.ccbi"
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

		local winSize = cc.Director:sharedDirector():getIFWinSize()
		self:setContentSize(winSize)

		local extH = self:getExtendHeight()
		self.m_mainNode:setPositionY(self.m_mainNode:getPositionY() + extH / 2)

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

		local goType = CCCommonUtilsForLua:call("getPropByIdGroup", "daily_quest", self.m_itemId, "gotype")
		local go = CCCommonUtilsForLua:call("getPropByIdGroup", "daily_quest", self.m_itemId, "go")
		if string.isNilOrEmpty(goType) and string.isNilOrEmpty(go) then
			self.m_goBtn:setVisible(false)
		end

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

		return true
	end

	return false
end

function DailyActiveItemInfoView:onGoClick(pSender, pCCControlEvent)
	local itemId = self.m_itemId
	PopupViewController:call("removeAllPopupView")
	DailyActiveController:call("goActTarget", itemId)
end

function DailyActiveItemInfoView:onEnter()

end

function DailyActiveItemInfoView:onExit()

end

function DailyActiveItemInfoView:onCleanup()

end

function DailyActiveItemInfoView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function DailyActiveItemInfoView:onTouchEnded(x, y)
	if (not isTouchInside(self.m_touchNode, x, y) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20)) then
		PopupViewController:call("removePopupView", self)
	end
end

return DailyActiveItemInfoView