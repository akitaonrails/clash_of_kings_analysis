local Music_Daily_Effect = "daily_active_effect" --活跃度音效
local DAILYQEUST_BOX_INIT = "DAILYQEUST_BOX_INIT"

local EFFECT_VALUE_DAILY_ACTIVE = 6002 -- 付费用：日常活跃（含周常）奖励提高

local NewDailyActiveBoxInfoView = class("NewDailyActiveBoxInfoView",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveBoxInfoView.__index = NewDailyActiveBoxInfoView

function NewDailyActiveBoxInfoView:create(itemId, index)
	local view = NewDailyActiveBoxInfoView.new()
	if (view:initView(itemId, index)) then
		return view
	end
end

function NewDailyActiveBoxInfoView:initView(itemId, index)
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)

		CCLoadSprite:call("doResourceByCommonIndex", 502, true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "NewDailyActiveBoxInfoView.ccbi"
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
				self.m_statusCardNo:setVisible(true)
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
		--self.m_listNode:addChild(self.m_tableView)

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

	return false
end

function NewDailyActiveBoxInfoView:initBoxInfo()
	local boxInfo = DailyActiveController:call("shared"):call("m_boxInfo")
	local info = boxInfo[tonumber(self.m_itemId)]
	-- self.m_titleTTF:setVisible(true)
	-- self.m_congratureNode:setVisible(false)
	self.scheduleCount = 0

	local state = info:getProperty("state")
	if (state == BOX_COMPLETE) then
		-- self.m_titleTTF:setVisible(false)
		-- self.m_congratuTTF:setString(getLang("107502"))
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249120"))
		-- self.m_congratureNode:setVisible(true)
		-- self:addParticle()
	elseif (state == BOX_UN_COMPLETE) then
		-- self.m_titleTTF:setString(getLang("133267", tostring(self.m_index)))
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249120"))
		self.m_okBtn:setEnabled(false)
	elseif (state == BOX_GET_REWARD) then
		-- self.m_titleTTF:setString(getLang("133109"))
		CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang("4249121"))
	end

	self.m_data = info:getProperty("reward")
end

function NewDailyActiveBoxInfoView:onOkClick(pSender, pCCControlEvent)
	local boxInfo = DailyActiveController:call("shared"):call("m_boxInfo")
	local info = boxInfo[tonumber(self.m_itemId)]
	local state = info:getProperty("state")
	if (state == BOX_COMPLETE) then
		DailyActiveController:call("getBoxReward", self.m_itemId)
	end
	self:doCloseAction()
end

function NewDailyActiveBoxInfoView:doCloseAction()
	PopupViewController:call("removePopupView", self)
end

function NewDailyActiveBoxInfoView:addParticle()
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

function NewDailyActiveBoxInfoView:playGiftAnim(dt)
	local newBatch = ParticleController:call("createParticleBatch")
	for i = 1, 4 do
		local path = string.format("Fireworks_%d", i)
		local particle = ParticleController:call("createParticle", path)
		particle:setAutoRemoveOnFinish(true)
		newBatch:addChild(particle)
	end

	local winSize = cc.Director:sharedDirector():getIFWinSize()
	-- local x = math.random(1, math.huge) % winSize.width
	-- local y = math.random(1, math.huge) % winSize.height
	local x = math.random(1, 65535) % winSize.width --math.huge返回的值不可用，zhulihua
	local y = math.random(1, 65535) % winSize.height

	newBatch:setPosition(ccp(x, y))
	self:addChild(newBatch)

	self.scheduleCount = self.scheduleCount + 1

	if (self.scheduleCount == 5) then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
		self.giftAniSchedule = nil
	end
end

function NewDailyActiveBoxInfoView:reloadData(pObj)
	self:initBoxInfo()
	self.m_tableView:reloadData()
end

function NewDailyActiveBoxInfoView:cellSizeForTable(tab, idx)
	return 548, 70
end

function NewDailyActiveBoxInfoView:tableCellAtIndex(tab, idx)
	if (idx >= self.m_data:count()) then return end

	local dict = self.m_data:objectAtIndex(idx)
	local cell = tab:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(dict) end
	else
		Drequire "game.NewDailyActive.NewDailyActiveBoxInfoCell"
		local node = NewDailyActiveBoxInfoCell:create(dict)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function NewDailyActiveBoxInfoView:numberOfCellsInTableView(tab)
	--MyPrint("NewDailyActiveBoxInfoView numberOfCellsInTableView", self.m_data:count())
	return self.m_data:count()
end

function NewDailyActiveBoxInfoView:onEnter()
	self.m_tableView:reloadData()
	local function callback1(pObj) self:reloadData(pObj) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, DAILYQEUST_BOX_INIT)
end

function NewDailyActiveBoxInfoView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_BOX_INIT)
	if self.giftAniSchedule then 
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
	end
end

function NewDailyActiveBoxInfoView:onCleanup()
	-- body
end

function NewDailyActiveBoxInfoView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function NewDailyActiveBoxInfoView:onTouchEnded(x, y)
	if ( (not isTouchInside(self.m_touchNode, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:doCloseAction()
	end
end

function NewDailyActiveBoxInfoView:onCloseButtonClick()
	self:doCloseAction()
end

function NewDailyActiveBoxInfoView:onStatusCardBuy()
	if CCCommonUtilsForLua:isFunOpenByKey("month_card") then
        CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
	else
		local view = MonthCardView:call("create")
		PopupViewController:addPopupInView(view)
	end
	PopupViewController:call("removePopupView", self)
end

return NewDailyActiveBoxInfoView