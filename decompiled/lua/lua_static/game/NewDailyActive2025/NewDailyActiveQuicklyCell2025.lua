
NewDailyActiveQuicklyCell2025 = class("NewDailyActiveQuicklyCell2025",
	function()
		return cc.Layer:create()
	end
)
NewDailyActiveQuicklyCell2025.__index = NewDailyActiveQuicklyCell2025

function NewDailyActiveQuicklyCell2025:create(cellData)
	local view = NewDailyActiveQuicklyCell2025.new()
	if view:initView(cellData) then return view end
	return nil
end

function NewDailyActiveQuicklyCell2025:ctor()
    self.ctrl = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()
end

function NewDailyActiveQuicklyCell2025:initView(cellData)
	self.m_itemId = cellData.id
	local ccbiUrl = "NewDailyActiveQuicklyCellV2"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
	self:addChild(node)
	registerNodeEventHandler(self)
	self:setContentSize(node:getContentSize())
	self:setData(cellData)
	return true
end

function NewDailyActiveQuicklyCell2025:setData(info)
	self.m_itemId = info.id

	self:stopAllActions()
	self:setScale(1.0)

	self.m_iconNode:removeAllChildren()
	local icon = CCLoadSprite:call("createSprite", info.icon)
	CCCommonUtilsForLua:setSpriteMaxSize(icon, 70, true)
	self.m_iconNode:addChild(icon)

	self.m_nameLabel:setString(getLang(info.name))

	local times = info.times
	local totalTimes = info.totalTimes
	local point = tonumber(info.point)
	local costitem = atoi(info.costitem)
	self.m_numLabel:setString(tostring(times * point) .. '/' .. tostring(totalTimes * point))

	self.m_btnIconNode:removeAllChildren()
	local quicklyItem = self.ctrl.m_quicklyItem
	local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(quicklyItem))
	local toolIconStr = toolInfo:getProperty("icon") .. ".png"
	local toolIcon = CCLoadSprite:call("createSprite", toolIconStr)
	CCCommonUtilsForLua:setSpriteMaxSize(toolIcon, 28, true)
	self.m_btnIconNode:addChild(toolIcon)

	
	local curCost = math.ceil((totalTimes - times) * point / costitem)
	self.m_btnLabel:setString(CC_CMDITOA(curCost))

end

function NewDailyActiveQuicklyCell2025:onEnter()
	local function callback(pObj)
		local itemId = pObj:valueForKey("itemId"):getCString()
		if self.m_itemId == "" or self.m_itemId == itemId then
			self:runAction(cc.ScaleTo:create(1.0, 0))
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, 'DAILYQEUST_INIT_2_2025')
end

function NewDailyActiveQuicklyCell2025:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'DAILYQEUST_INIT_2_2025')
end

function NewDailyActiveQuicklyCell2025:onOkButtonClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.NewDailyActive2025.NewDailyActiveQuicklyDetailView2025"):create(self.m_itemId)
	PopupViewController:call("addPopupView", view)
end

return NewDailyActiveQuicklyCell2025