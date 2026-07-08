local NewDailyActiveQuicklyView2025 = class("NewDailyActiveQuicklyView2025",
	function() 
		return PopupBaseView:create() 
	end
)
NewDailyActiveQuicklyView2025.__index = NewDailyActiveQuicklyView2025

function NewDailyActiveQuicklyView2025:create()
	local view = NewDailyActiveQuicklyView2025.new()
	if view:initView() then
		return view
	end
end

function NewDailyActiveQuicklyView2025:ctor()
    self.ctrl = require('game.NewDailyActive2025.NewDailyActiveController2025').getInstance()
end

function NewDailyActiveQuicklyView2025:initView()
	if self:init(true, 0) then
		self:setHDPanelFlag(true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "NewDailyActiveQuicklyViewV2.ccbi"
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

		local listSize = self.m_listNode:getContentSize()
		self.m_tableView = cc.TableView:create(listSize)
		self.m_listNode:removeAllChildren()
		self.m_listNode:addChild(self.m_tableView)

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
		self.m_tableView:registerScriptHandler(cellSizeForTable, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(tableCellAtIndex, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(numberOfCellsInTableView, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

		if self.ctrl.m_hasInit then
			self:reloadData()
		end

		self.m_titleLabel:setString(getLang("4249104"))
		self.m_desLabel:setString(getLang("4249106"))
		self.m_tagLabel1:setString(getLang("4249107"))
		self.m_tagLabel2:setString(getLang("4249108"))

		self.m_finishiAllTitle:setString(getLang("4249157"))

		self.m_finishiAllIcon:removeAllChildren()
		local quicklyItem = self.ctrl.m_quicklyItem
		local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(quicklyItem))
		local toolIconStr = toolInfo:getProperty("icon") .. ".png"
		local toolIcon = CCLoadSprite:call("createSprite", toolIconStr)
		CCCommonUtilsForLua:setSpriteMaxSize(toolIcon, 28, true)
		self.m_finishiAllIcon:addChild(toolIcon)

		return true
	end

	return false
end

function NewDailyActiveQuicklyView2025:onEnter()
	local function callback1(pObj) self:reloadData(pObj) end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'DAILYQEUST_INIT_2025')
	local function callback2(pObj)
		self.m_hadQuickly = true
		local delatTime = cc.DelayTime:create(1.0)
		local function func()
			self:reloadData()
			if #self.m_data <= 0 then
				PopupViewController:call("removePopupView", self)
			end
		end
		local callFunc = cc.CallFunc:create(func)
		self:runAction(cc.Sequence:create(delatTime, callFunc))
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, 'DAILYQEUST_INIT_2_2025')
end

function NewDailyActiveQuicklyView2025:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'DAILYQEUST_INIT_2025')
	CCSafeNotificationCenter:unregisterScriptObserver(self, 'DAILYQEUST_INIT_2_2025')
	if self.m_hadQuickly then
		CCSafeNotificationCenter:call("postNotification", 'DAILYQEUST_INIT_2025')
	end
end

function NewDailyActiveQuicklyView2025:reloadData(pObj)
	local resetOffset = false
	if self.m_data then
		resetOffset = true
	end
	self.m_data = self.ctrl:getUncompletedSortItemArr()
	local offset = self.m_tableView:getContentOffset()
	local minOffset = self.m_tableView:minContainerOffset()
	local maxOffset = self.m_tableView:maxContainerOffset()
	offset.y = offset.y + 80
	if offset.y > maxOffset.y then
		offset.y = maxOffset.y
	elseif offset.y < minOffset.y then
		offset.y = minOffset.y
	end
	self.m_tableView:reloadData()
	if resetOffset then
		self.m_tableView:setContentOffset(offset)
	end

	local totalCost = 0
	for i = 1, #self.m_data do
		local taskId = self.m_data[i].id
		totalCost = totalCost + self.ctrl:GetDailyTaskFinishCost(taskId)
	end
	self.m_finishiAllNum:setString(CC_CMDITOA(totalCost))
	self.m_finishAllBtn:setEnabled(#self.m_data > 0)
end

function NewDailyActiveQuicklyView2025:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function NewDailyActiveQuicklyView2025:onTouchEnded(x, y)
	if (not isTouchInside(self.m_touchNode, x, y)) and ccpDistance(ccp(x, y), self.m_touchPoint) < 20 then
		PopupViewController:call("removePopupView", self)
	end
end

function NewDailyActiveQuicklyView2025:cellSizeForTable(tab, idx)
	return 548, 80
end

function NewDailyActiveQuicklyView2025:tableCellAtIndex(tab, idx)
	local luaIdx = idx + 1
	if luaIdx > #self.m_data then return end

	local cellData = self.m_data[luaIdx]
	local cell = tab:dequeueCell()
	if cell then
		local node = cell:getChildByTag(999)
		if node then node:setData(cellData) end
	else
		local node = Drequire("game.NewDailyActive2025.NewDailyActiveQuicklyCell2025"):create(cellData)
		node:setTag(999)
		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end

	return cell
end

function NewDailyActiveQuicklyView2025:numberOfCellsInTableView(tab)
	return #self.m_data
end

function NewDailyActiveQuicklyView2025:onCloseButtonClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removePopupView", self)
end

function NewDailyActiveQuicklyView2025:onFinishAllClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.NewDailyActive2025.NewDailyActiveQuicklyDetailView2025"):create("")
	PopupViewController:call("addPopupView", view)
end

return NewDailyActiveQuicklyView2025