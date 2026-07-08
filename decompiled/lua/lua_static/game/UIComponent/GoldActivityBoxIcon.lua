local GoldActivityBoxIcon = class("GoldActivityBoxIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
local ReminderMgrIns = require("game.LiBao.NewLibaoReminder.NewLibaoReminderMgr").getInstance()
function GoldActivityBoxIcon.create(iconSize, contentSize)
	local view = GoldActivityBoxIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function GoldActivityBoxIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self:initUI()
	self.v_isOpen = FunOpenController:isOpen(FUN_ICON_UI_Gift)
	return true
end

function GoldActivityBoxIcon:onEnter()
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, GOLDEXCHANGE_LIST_CHANGE)
	ReminderMgrIns:getEvent('resetNewUpdate'):add(self.resetRedDot,self)
end

function GoldActivityBoxIcon:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, GOLDEXCHANGE_LIST_CHANGE)
	ReminderMgrIns:getEvent('resetNewUpdate'):remove(self.resetRedDot,self)
end

function GoldActivityBoxIcon:initUI()
	local iconSize = self:getContentSize()
	local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(iconSize.width*0.5, iconSize.height*0.5)
	self:addChild(bg)
end

function GoldActivityBoxIcon:updateUI()
	self:setVisible(false)
	local iconSize = self:getContentSize()
	if GlobalDataCtr.getAnalyticID() == "common" then
		return
	end
	local hasPopItem = LiBaoController.getInstance():hasItemByType("3")
	if not hasPopItem then
		return
	end

	if self.v_isOpen then
		if self.m_box then
			self.m_box:removeFromParent()
		end
		local box = nil
		if CCCommonUtilsForLua:isFunOpenByKey("Gold_Icon_In_Lua") then
			box = Drequire("game.LiBao.LibaoExchangeCommonIcon").create()
		else
			box = ActivityBox:call("create", 0)
		end
		if box then
			self:setVisible(true)
			self:addChild(box)
			local iconSize = self:getContentSize()
			box:setPosition(cc.p(iconSize.width*0.5+10, iconSize.height*0.5+10))
		end
		self.m_box = box

		if ReminderMgrIns:isOpen() then
			ReminderMgrIns:updateLibaoLocalData()
			self:resetRedDot()
		end
	end
end

function GoldActivityBoxIcon:touchEvent()
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
	LiBaoController.getInstance():showLiBaoView("showExchangePopup")
	AppLibHelper:call("triggerEventPromotionForAdwords1", TriggerEventPromotionType.eTriggerEventPromotion_ClickOnGift)
	LogController:sendUserBehaviorEvent("right", 1, "gift")
end

function GoldActivityBoxIcon:onSceneChanged(sceneId)
	self.v_isOpen = FunOpenController:isOpen(FUN_ICON_UI_Gift)
	if self.v_isOpen and self:isVisible() == false then
		self:updateUI()
	end
end

function GoldActivityBoxIcon:resetRedDot()
	if ReminderMgrIns:checkNewUpdateLibao() or ReminderMgrIns:isCanGetFreeRwd() then
		self:getRedDot():setVisible(true)
	else
		self:tryHideRedDot(  )
	end
end

function GoldActivityBoxIcon:tryHideRedDot(  )
	local redDot = self.m_redDot
	if redDot then
		redDot:setVisible(false)
	end
end

function GoldActivityBoxIcon:getRedDot(  )
	local redDot = self.m_redDot
	if not redDot then
		redDot = utils.getExtendClass("redDot"):create()
		self:addChild(redDot)
		redDot:setVisible(false)
		redDot:setPosition(cc.p(self.m_iconSize.width-10,self.m_iconSize.height-10))
		self.m_redDot = redDot
	end
	return redDot
end

return GoldActivityBoxIcon