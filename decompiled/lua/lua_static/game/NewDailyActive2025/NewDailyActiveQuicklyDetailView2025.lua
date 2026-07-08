local STATE_IDLE    = 1
local STATE_WAITING = 2

local NewDailyActiveQuicklyDetailView2025 = class("NewDailyActiveQuicklyDetailView2025",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveQuicklyDetailView2025.__index = NewDailyActiveQuicklyDetailView2025

function NewDailyActiveQuicklyDetailView2025:create(itemId)
	local view = NewDailyActiveQuicklyDetailView2025.new()
	if view:initView(itemId) then
		return view
	end
	return nil
end

function NewDailyActiveQuicklyDetailView2025:ctor()
    self.ctrl = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()
end

function NewDailyActiveQuicklyDetailView2025:initView(itemId)
	if self:init(true, 0) then
		self:setHDPanelFlag(true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "NewDailyActiveQuicklyDetailView.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)
		self:addChild(node)
		registerNodeEventHandler(self)

		local winSize = cc.Director:sharedDirector():getIFWinSize()
		self:setContentSize(winSize)

		if CCCommonUtilsForLua:isIosAndroidPad() then
			self.m_mainNode:setScale(2)
		end

		self.touchLayer = cc.Layer:create()
		self:addChild(self.touchLayer)
		local function touchHandle( eventType, x, y )
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "ended" then
				self:onTouchEnded(x, y)
			end
		end
		self.touchLayer:registerScriptTouchHandler(touchHandle)
		self.touchLayer:setTouchEnabled(true)
		self.touchLayer:setSwallowsTouches(false)

		self.m_state = STATE_IDLE
		self.m_itemId = itemId
		self.m_curCost = 0
		self.m_cnt = 0
		self:setData(itemId)

		return true
	end

	return false
end

function NewDailyActiveQuicklyDetailView2025:setData(itemId)
	self.m_itemId = itemId or ""
	self.m_quicklyItem = self.ctrl.m_quicklyItem

	if self.m_itemId == "" then
		self.m_titleLabel:setString(getLang("4249157"))
		self.m_desLabel:setString(getLang("4249158"))
	else
		self.m_titleLabel:setString(getLang("4249104"))
		self.m_desLabel:setString(getLang("4249110"))
	end

	CCCommonUtilsForLua:setButtonTitle(self.m_okButton, getLang("4249111"))
	CCCommonUtilsForLua:setButtonTitle(self.m_btnCancel, getLang("cancel_btn_label"))

	self.m_iconNode:removeAllChildren()
	local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(self.m_quicklyItem))

	local toolBgIconStr = CCCommonUtilsForLua:call("getToolBgByColor", toolInfo:getProperty("color"))
	local toolBgIcon = CCLoadSprite:call("createSprite", toolBgIconStr)
	CCCommonUtilsForLua:setSpriteMaxSize(toolBgIcon, 95, true)
	self.m_iconNode:addChild(toolBgIcon)

	local toolIconStr = toolInfo:getProperty("icon") .. ".png"
	local toolIcon = CCLoadSprite:call("createSprite", toolIconStr)
	CCCommonUtilsForLua:setSpriteMaxSize(toolIcon, 95, true)
	self.m_iconNode:addChild(toolIcon)

	self.m_cnt = tonumber(toolInfo:call("getCNT"))
	self.m_curCost = 0
	if self.m_itemId == "" then
		local data = self.ctrl:getUncompletedSortItemArr()
		for i = 1, #data do
			local taskId = data[i].id
			self.m_curCost = self.m_curCost + self.ctrl:GetDailyTaskFinishCost(taskId)
		end
	else
		self.m_curCost = self.ctrl:GetDailyTaskFinishCost(self.m_itemId)
	end

	self.m_numLabel:setString(CC_ITOA_K(self.m_cnt) .. '/' .. CC_CMDITOA(self.m_curCost))
	if self.m_curCost <= self.m_cnt then
		self.m_numLabel:setColor(cc.c3b(236, 220, 170))
	else
		self.m_numLabel:setColor(cc.c3b(255, 35, 35))
	end

end

function NewDailyActiveQuicklyDetailView2025:onEnter()
	local function callback1(pObj) self:onCompleteDailyTaskDirectlySuccess(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, 'MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS_2025')

	local function callback2(pObj) self:onCompleteDailyTaskDirectlyFail(pObj) end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler2, 'MSG_COMPLETE_DAILY_TASK_DIRECTLY_FAIL_2025')

	local function callback3(pObj) self:onCompleteDailyAllTaskDirectlySuccess(pObj) end
	local handler3 = self:registerHandler(callback3)
	CCSafeNotificationCenter:call("registerScriptObserver", self, handler3, 'MSG_COMPLETE_DAILY_ALL_TASK_DIRECTLY_SUCCESS_2025')
end

function NewDailyActiveQuicklyDetailView2025:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_COMPLETE_DAILY_TASK_DIRECTLY_SUCCESS_2025')
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_COMPLETE_DAILY_TASK_DIRECTLY_FAIL_2025')
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'MSG_COMPLETE_DAILY_ALL_TASK_DIRECTLY_SUCCESS_2025')
end

function NewDailyActiveQuicklyDetailView2025:onCompleteDailyTaskDirectlySuccess(dict)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(self.m_itemId), "itemId")
	CCSafeNotificationCenter:call("postNotification", 'DAILYQEUST_INIT_2_2025', dict)
	PopupViewController:call("removePopupView", self)
end

function NewDailyActiveQuicklyDetailView2025:onCompleteDailyTaskDirectlyFail(dict)
	self.m_state = STATE_IDLE
	self.m_okButton:setEnabled(true)
end

function NewDailyActiveQuicklyDetailView2025:onCompleteDailyAllTaskDirectlySuccess(dict)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(""), "itemId")
	CCSafeNotificationCenter:call("postNotification", 'DAILYQEUST_INIT_2_2025', dict)
	PopupViewController:call("removePopupView", self)
end

function NewDailyActiveQuicklyDetailView2025:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function NewDailyActiveQuicklyDetailView2025:onTouchEnded(x, y)
	if (not isTouchInside(self.m_touchNode, x, y)) and ccpDistance(ccp(x, y), self.m_touchPoint) < 20 then
		if self.m_state == STATE_IDLE then
			SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
			PopupViewController:call("removePopupView", self)
		end
	end
end

function NewDailyActiveQuicklyDetailView2025:onCloseButtonClick()
	if self.m_state == STATE_IDLE then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
		PopupViewController:call("removePopupView", self)
	end
end

function NewDailyActiveQuicklyDetailView2025:onOkButtonClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if self.m_curCost <= self.m_cnt then
		self.m_state = STATE_WAITING
		self.m_okButton:setEnabled(false)

		if self.m_itemId == "" then
			self.ctrl:reqCompleteDailyAllTaskDirectly()
		else
			self.ctrl:reqCompleteDailyTaskDirectly(self.m_itemId)
		end

		-- resetting
		local delatTime = cc.DelayTime:create(10.0)
		local function func()
			self.m_state = STATE_IDLE
			self.m_okButton:setEnabled(true)
		end
		local callFunc = cc.CallFunc:create(func)
		self:runAction(cc.Sequence:create(delatTime, callFunc))

	else
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_quicklyItem)
		PopupViewController:call("addPopupView", view)
		PopupViewController:call("removePopupView", self)
	end
end

return NewDailyActiveQuicklyDetailView2025