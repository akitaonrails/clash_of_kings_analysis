local Music_Daily_Effect = "daily_active_effect" --活跃度音效
local DAILYQEUST_BOX_INIT = "DAILYQEUST_BOX_INIT"

local integrateSignInRewardView = class("integrateSignInRewardView",
	function() 
		return PopupBaseView:create() 
	end
)
integrateSignInRewardView.__index = integrateSignInRewardView

function integrateSignInRewardView:create (rewardId)
	local view = integrateSignInRewardView.new()
	if view:initView(rewardId) then
		return view
	end
end

function integrateSignInRewardView:initView (rewardId)
	if self:init(true, 0) then
		self:setHDPanelFlag(true)

		CCLoadSprite:call("doResourceByCommonIndex", 502, true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "DailyActiveBoxInfoView_v2.ccbi"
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
		self.ipadlike = CCCommonUtilsForLua:isIosAndroidPad()
		if (not self.ipadlike) then
			self.m_mainNode:setPositionY(self.m_mainNode:getPositionY() + extH / 2)
		end

		self.m_rewardId = rewardId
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

		local function touchHandle (eventType, x, y)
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

		return true
	end

	return false
end

function integrateSignInRewardView:initBoxInfo()
	self.m_titleTTF:setVisible(true)
	self.m_congratureNode:setVisible(false)
	self.scheduleCount = 0

	self.m_titleTTF:setString(getLang('102139'))
	CCCommonUtilsForLua:setButtonTitle(self.m_okBtn, getLang('101274')) -- 确定
	-- self.m_okBtn:setVisible(false)

	self.m_data = GlobalData:call("getCachedRewardData", self.m_rewardId)
	-- self.m_data = info:getProperty("reward")
end

function integrateSignInRewardView:onOkClick (pSender, pCCControlEvent)
	self:doCloseAction()
end

function integrateSignInRewardView:doCloseAction ()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removePopupView", self)
end

function integrateSignInRewardView:reloadData(pObj)
	self:initBoxInfo()
	self.m_tableView:reloadData()
end

function integrateSignInRewardView:cellSizeForTable(tab, idx)
	return 530, 100
end

function integrateSignInRewardView:tableCellAtIndex(tab, idx)
	if (idx >= self.m_data:count()) then return end

	local dict = self.m_data:objectAtIndex(idx)
	local cell = tab:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(dict) end
	else
		Drequire("game.quest.QuestRewardInfoView")
		local node = QuestRewardInfoCell:create(dict)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end
	return cell
end

function integrateSignInRewardView:numberOfCellsInTableView(tab)
	--MyPrint("integrateSignInRewardView numberOfCellsInTableView", self.m_data:count())
	return self.m_data:count()
end

function integrateSignInRewardView:onEnter()
	self.m_tableView:reloadData()
	local function callback1(pObj) self:reloadData(pObj) end
	local t = tolua.cast(self, "cc.Node")
	local handler1 = t:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, DAILYQEUST_BOX_INIT)
end

function integrateSignInRewardView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, DAILYQEUST_BOX_INIT)
	if self.giftAniSchedule then 
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.giftAniSchedule) 
	end
end

function integrateSignInRewardView:onCleanup()
	-- body
end

function integrateSignInRewardView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function integrateSignInRewardView:onTouchEnded(x, y)
	if ( (not isTouchInside(self.m_touchNode, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:doCloseAction()
	end
end

return integrateSignInRewardView