local ManualMainView = class("ManualMainView",
	function()
		return PopupBaseView:create() 
	end
)
ManualMainView.__index = ManualMainView

local ManualMainCell = class("ManualMainCell",
	function()
		return cc.Layer:create()
	end
)
ManualMainCell.__index = ManualMainCell

local manager = require("game.manual.ManualManager")

function ManualMainView:create()
	local view = ManualMainView.new()
	if view:initView() then return view end
end

function ManualMainView:initView()
	if (self:init(true, 0)) then
		self:setIsHDPanel(true)

		CCLoadSprite:call("doResourceByCommonIndex", 11, true)
		CCLoadSprite:call("doResourceByCommonIndex", 506, true)

		local addHeight = self:getExtendHeight()
		local winSize = cc.Director:sharedDirector():getIFWinSize()
		local bgBatch = CCCommonUtilsForLua:call("makeBatchBG", self, winSize, ccp(0, 0), 1)
		bgBatch:setPositionY(-addHeight)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "Manual_lua.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent( event )
			if event == "enter" then
				self:onEnter()
		    elseif event == "exit" then
		    	self:onExit()
		    end
		end
		node:registerScriptHandler(onNodeEvent)

		self:addChild(node)

		local nodeSize = node:getContentSize()
		self:setContentSize(nodeSize)

		--manager:initConfig()
		manager:visitSystem("first")
		manager:saveLocalShowCD()

		self.m_data = manager:getManualConfig()
		self.m_titleTxt:setString(getLang("161000"))
		self.m_listNode:setPositionY(self.m_listNode:getPositionY() - addHeight)
		self.m_detailNode:setVisible(false)

		MyPrint("addHeight", addHeight)
		local oldSize = self.m_listNode:getContentSize()
		self.m_listNode:setContentSize(cc.size(oldSize.width, oldSize.height + addHeight))

		self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		--self.m_tableView:setTouchEnabled(false)
		self.m_listNode:addChild(self.m_tableView)

		return true
	end

	return false
end

function ManualMainView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.m_tableView:reloadData()
	self.m_tableView:setTouchEnabled(false)
	self.m_tableView:setTouchEnabled(true)
end

function ManualMainView:onExit()
	-- body
end

function ManualMainView:cellSizeForTable(table, idx)
	if (idx >= #self.m_data) then return 0, 0 end

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		--return 1531, 542
	end

	return 638, 226
end

function ManualMainView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_data) then return end

	local cell = table:dequeueCell()
	if cell then
		local node = cell:getChildByTag(666)
		node:setData(self.m_data[idx + 1])
	else
		cell = cc.TableViewCell:create()
		local node = ManualMainCell:create(self.m_data[idx + 1])
		node:setTag(666)
		cell:addChild(node)
	end
	
	return cell
end

function ManualMainView:numberOfCellsInTableView(table)
	MyPrint("numberOfCellsInTableView", #self.m_data)
	return #self.m_data
end

function ManualMainView:onTipBtnClick()
	FaqHelper:call("showSingleFAQ", "45260")
end


-----------------------ManualMainCell--------------------------

function ManualMainCell:create(data)
	local node = ManualMainCell.new()
	if node:initNode(data) then
		return node 
	end
end

function ManualMainCell:initNode(data)
	local proxy = cc.CCBProxy:create()
	local ccbUri = "ManualCell_lua.ccbi"
	local node = CCBReaderLoad(ccbUri, proxy, self)

	if (CCCommonUtilsForLua:isIosAndroidPad()) then
		--self:setScale(2.4)
	end

	self:addChild(node)
	self:setData(data)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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

function ManualMainCell:setData(data)
	self.m_data = data

	-- 加载动态资源
	local zipName = "manual"
	local plistName= "manual.plist"
	local icon = self.m_data.pic .. ".png"
	MyPrint("ManualMainCell icon", icon)
	local iconSpr = createDynamicResSpr(zipName, plistName, icon, "Common/common506.plist", "57084_ad1.png")
	--local icon = CCLoadSprite:call("createSprite", "57084_ad1.png")
	local clipNode = CCClipNode:call("create", 622, 206)
	clipNode = tolua.cast(clipNode, "cc.Node")
	clipNode:setAnchorPoint(ccp(0, 0))
	--clipNode:ignoreAnchorPointForPosition(true)
	clipNode:addChild(iconSpr)
	--iconSpr:setAnchorPoint(ccp(0, 0))
	--iconSpr:ignoreAnchorPointForPosition(true)
	iconSpr:setPosition(320, 30)
	--iconSpr:setPositionY(0)

	self.m_picNode:addChild(clipNode)
	local name = data.name
	self.m_nameLabel:setString(getLang(name))

	local visible = manager:isSystemSetNewVisible(self.m_data.child)
	self.m_newNode:setVisible(visible) 
end

function ManualMainCell:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)

	if isTouchInside(self.m_bgNode, x, y) then
		return true
	end

	return false
end

function ManualMainCell:onTouchEnded(x, y)
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 20) then
		return
	end

	local view = require("game.manual.ManualDetailView"):create(self.m_data)
	PopupViewController:addPopupInView(view)
end

return ManualMainView