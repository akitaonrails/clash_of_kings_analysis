local DAILYQEUST_INIT_2 = "DAILYQEUST_INIT_2"

NewDailyActiveQuicklyCell = class("NewDailyActiveQuicklyCell",
	function()
		return cc.Layer:create()
	end
)
NewDailyActiveQuicklyCell.__index = NewDailyActiveQuicklyCell

function NewDailyActiveQuicklyCell:create(itemId)
	local view = NewDailyActiveQuicklyCell.new()
	if view:initView(itemId) then
		return view
	end
	return nil
end

function NewDailyActiveQuicklyCell:initView(itemId)
	local ccbiUrl = "NewDailyActiveQuicklyCell"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	node:registerScriptHandler(onNodeEvent)
	self:addChild(node)
	self:setContentSize(node:getContentSize())
	self:setData(itemId)
	return true
end

function NewDailyActiveQuicklyCell:setData(itemId)
	self.m_itemId = itemId

	self:stopAllActions()
	self:setScale(1.0)

	local itemInfo = DailyActiveController:call("shared"):getProperty("m_itemInfo")
	local info = itemInfo[itemId]

	self.m_iconNode:removeAllChildren()
	local icon = CCLoadSprite:call("createSprite", info:getProperty("icon"))
	CCCommonUtilsForLua:setSpriteMaxSize(icon, 80, true)
	self.m_iconNode:addChild(icon)

	self.m_nameLabel:setString(info:getProperty("name"))

	local times = info:getProperty("times")
	local totalTimes = info:getProperty("totalTimes")
	local point = info:getProperty("point")
	self.m_numLabel:setString(tostring(times * point) .. '/' .. tostring(totalTimes * point))

	self.m_btnIconNode:removeAllChildren()
	local quicklyItem = DailyActiveController:call("shared"):getProperty("m_quicklyItem")
	local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(quicklyItem))
	local toolIconStr = toolInfo:getProperty("icon") .. ".png"
	local toolIcon = CCLoadSprite:call("createSprite", toolIconStr)
	CCCommonUtilsForLua:setSpriteMaxSize(toolIcon, 36, true)
	self.m_btnIconNode:addChild(toolIcon)

	local totalTimes = info:getProperty("totalTimes")
	local times = info:getProperty("times")
	local point = info:getProperty("point")
	local costitem = info:getProperty("costitem")
	local curCost = math.ceil((totalTimes - times) * point / costitem)
	self.m_btnLabel:setString(CC_CMDITOA(curCost))

end

function NewDailyActiveQuicklyCell:onEnter()
	local function callback(pObj)
		local itemId = pObj:valueForKey("itemId"):getCString()
		if self.m_itemId == "" or self.m_itemId == itemId then
			self:runAction(cc.ScaleTo:create(1.0, 0))
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, DAILYQEUST_INIT_2)
end

function NewDailyActiveQuicklyCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_INIT_2)
end

function NewDailyActiveQuicklyCell:onOkButtonClick()
	local view = Drequire("game.NewDailyActive.NewDailyActiveQuicklyDetailView"):create(self.m_itemId)
	PopupViewController:call("addPopupView", view)
end

return NewDailyActiveQuicklyCell