local Music_Daily_Effect = "daily_active_effect" --活跃度音效

local EFFECT_VALUE_DAILY_ACTIVE = 6002 -- 付费用：日常活跃（含周常）奖励提高

local NewDailyActiveBoxInfoView2025 = class("NewDailyActiveBoxInfoView2025",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveBoxInfoView2025.__index = NewDailyActiveBoxInfoView2025

function NewDailyActiveBoxInfoView2025:create(itemId, index)
	local view = NewDailyActiveBoxInfoView2025.new()
	if view:initView(itemId, index) then return view end
end

function NewDailyActiveBoxInfoView2025:ctor()
    self.ctrl = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()
end

function NewDailyActiveBoxInfoView2025:initView(itemId, index)
	if self:init(true, 0) == false then
		print("init error")
    	return false
	end

	self:setHDPanelFlag(true)

	local proxy = cc.CCBProxy:create()
	local ccbUri = "NewDailyActiveBoxInfoViewV2.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
	registerNodeEventHandler(self)

	local winSize = getWinSize()
	self:setContentSize(winSize)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.m_mainNode:setScale(2)
	end
	self.m_okBtn:setEnabled(true)

	-- 特权周卡
	if CCCommonUtilsForLua:isFunOpenByKey("status_card") then
		self.m_statusCard:setVisible(true)
		local effctValue = CCCommonUtilsForLua:call("getEffectValueByNum", EFFECT_VALUE_DAILY_ACTIVE)
		if effctValue > 0 then
			self.m_statusCardYes:setVisible(true)
			self.m_statusCardNo:setVisible(false)
			self.m_statusCardYesTips:setString(getLang("301145", effctValue))
		else
			self.m_statusCardYes:setVisible(false)
			self.m_statusCardNo:setVisible(false) -- 屏蔽特权周卡购买
			self.m_statusCardNoTips:setString(getLang("301142"))
			CCCommonUtilsForLua:setButtonTitle(self.m_statusCardBuy, getLang("301146"))
		end
	else
		self.m_statusCard:setVisible(false)
	end

	self.m_itemId = itemId
	self.m_index = index
	self:initBoxInfo()

	local listSize = self.m_listNode:getContentSize()
	self.m_tableView = cc.TableView:create(listSize)

	local cellSizeForTable = function(tab, idx)
		return self:cellSizeForTable(tab, idx)
	end
	local tableCellAtIndex = function(tab, idx)
		return self:tableCellAtIndex(tab, idx)
	end
	local numberOfCellsInTableView = function(tab)
		return self:numberOfCellsInTableView(tab)
	end

	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.m_listNode:addChild(self.m_tableView)

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.m_titleTTF:setString(getLang("133267", tostring(self.m_index)))
	self.m_msgLabel:setString(getLang("4249115"))

	return true
end

function NewDailyActiveBoxInfoView2025:initBoxInfo()
	local info = self.ctrl.m_boxInfo[self.m_index]
	self.scheduleCount = 0

	local state = info.state
	if (state == BOX_COMPLETE) then
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249120"))
	elseif (state == BOX_UN_COMPLETE) then
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249120"))
		self.m_okBtn:setEnabled(false)
	elseif (state == BOX_GET_REWARD) then
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249121"))
	end

	self.m_data = info.info or {}
end

function NewDailyActiveBoxInfoView2025:onOkClick(pSender, pCCControlEvent)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local info = self.ctrl.m_boxInfo[self.m_index]
	local state = info.state
	if state == BOX_COMPLETE then
		self.ctrl:reqBoxReward(info)
	end
	self:doCloseAction()
end

function NewDailyActiveBoxInfoView2025:doCloseAction()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removePopupView", self)
end

function NewDailyActiveBoxInfoView2025:addParticle()
	for i = 1, 6 do
		local path = string.format("DailyActivity_%d", i)
		local particle = ParticleController:call("createParticle", path)
		particle:setAutoRemoveOnFinish(true)
		if (i < 4) then
			self.m_particleNode1:addChild(particle)
		else
			self.m_particleNode2:addChild(particle)
		end
	end

	self.giftAniSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:playGiftAnim() end, 0.2, false)
	SoundController:call("sharedSound"):call("playEffects", Music_Daily_Effect)
end

function NewDailyActiveBoxInfoView2025:playGiftAnim(dt)
	local newBatch = ParticleController:call("createParticleBatch")
	for i = 1, 4 do
		local path = string.format("Fireworks_%d", i)
		local particle = ParticleController:call("createParticle", path)
		particle:setAutoRemoveOnFinish(true)
		newBatch:addChild(particle)
	end

	local winSize = cc.Director:sharedDirector():getIFWinSize()
	local x = math.random(1, 65535) % winSize.width
	local y = math.random(1, 65535) % winSize.height

	newBatch:setPosition(ccp(x, y))
	self:addChild(newBatch)

	self.scheduleCount = self.scheduleCount + 1

	if (self.scheduleCount == 5) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
		self.giftAniSchedule = nil
	end
end

function NewDailyActiveBoxInfoView2025:reloadData(pObj)
	self:initBoxInfo()
	self.m_tableView:reloadData()
end

function NewDailyActiveBoxInfoView2025:cellSizeForTable(tab, idx)
	return 542, 80
end

function NewDailyActiveBoxInfoView2025:tableCellAtIndex(tab, idx)
	local luaIdx = idx + 1
	if luaIdx > #self.m_data then return end

	local cellData = self.m_data[luaIdx]
	local cell = tab:dequeueCell()
	if cell then
		local node = cell:getChildByTag(666)
		if node then node:setData(cellData) end
	else
		local node = Drequire("game.NewDailyActive2025.NewDailyActiveBoxInfoCell2025"):create(cellData)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function NewDailyActiveBoxInfoView2025:numberOfCellsInTableView(tab)
	return #self.m_data
end

function NewDailyActiveBoxInfoView2025:onEnter()
	self.m_tableView:reloadData()
	local function callback1(pObj) self:reloadData(pObj) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'DAILYQEUST_BOX_INIT_2025')
end

function NewDailyActiveBoxInfoView2025:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'DAILYQEUST_BOX_INIT_2025')
	if self.giftAniSchedule then 
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
	end
end

function NewDailyActiveBoxInfoView2025:onCleanup()
	-- body
end

function NewDailyActiveBoxInfoView2025:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function NewDailyActiveBoxInfoView2025:onTouchEnded(x, y)
	if ( (not isTouchInside(self.m_touchNode, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:doCloseAction()
	end
end

function NewDailyActiveBoxInfoView2025:onCloseButtonClick()
	self:doCloseAction()
end

function NewDailyActiveBoxInfoView2025:onStatusCardBuy()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
        CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
	else
		local view = MonthCardView:call("create")
		PopupViewController:addPopupInView(view)
	end
	PopupViewController:call("removePopupView", self)
end

return NewDailyActiveBoxInfoView2025