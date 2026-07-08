FBHelpRecordView = class("FBHelpRecordView",
	function()
		return PopupBaseView:create()
	end
)
FBHelpRecordView.__index = FBHelpRecordView

function FBHelpRecordView:create()
	local view = FBHelpRecordView.new()
	if (view:initView()) then
		return view
	end
end

function FBHelpRecordView:initView()
	if self:init(true, 0) then 
		self:setHDPanelFlag(true)

		local ccbUri = "FBHelpRecordView_v2.ccbi"
		local proxy = cc.CCBProxy:create()
		local node = CCBReaderLoad(ccbUri, proxy, self)
		local size = node:getContentSize()
		self:setContentSize(size)
		self:addChild(node)

		local function onNodeEvent(event)
			if event == "enter" then
				--self:onEnter()
			elseif event == "exit" then
				self:onExit()
			end
		end
	  	node:registerScriptHandler(onNodeEvent)

		self.m_rewardTitle:setString(getLang("107065"))

		self.m_data = CCArray:create()
		self.m_data:retain()

		local viewSize = self.m_infoList:getContentSize()
	  	self.m_tableView = cc.TableView:create(viewSize)
	  	self.m_infoList:addChild(self.m_tableView)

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

		self.m_tip:setString(getLang("107066"))
		self.m_tip:setVisible(false)

		self.touchLayer = cc.Layer:create()
		self:addChild(self.touchLayer)

		local function touchHandle( eventType, x, y )
			MyPrint("touchHandle", eventType, x, y)
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
				self:onTouchMoved(x, y)
			else
				self:onTouchEnded(x, y)
			end
		end
		self.touchLayer:registerScriptTouchHandler(touchHandle)
		self.touchLayer:setTouchEnabled(true)
		self.touchLayer:setSwallowsTouches(false)

		local callback = function(dict)
			self:getServerData(dict)
		end

		require "game.command.MineHelpInfoCmd"
		local cmd = MineHelpInfoCmd.create(callback)
		cmd:send()

		return true
	end
	return false
end

function FBHelpRecordView:onExit()
	self.m_data:removeAllObjects()
	self.m_data:release()
	self = nil
end

function FBHelpRecordView:onTouchBegan(x, y)
	return true
end

function FBHelpRecordView:onTouchMoved(x, y)
	
end

function FBHelpRecordView:onTouchEnded(x, y)
	if (not isTouchInside(self.m_viewBg, x, y)) then
        self:call("closeSelf")
    end

end

function FBHelpRecordView:getServerData( dict )
	if (dict) then
		self.m_data:removeAllObjects()
		local arr = dict:objectForKey("result")
		MyPrint("getServerData arr", arr)
		if (arr) then
			self.m_data:addObjectsFromArray(arr)
			self.m_tableView:reloadData()
		end
	end
	local visible = self.m_data:count() <= 0 
	self.m_tip:setVisible(visible)
end

function FBHelpRecordView:cellSizeForTable( tab )
	return 590, 45
end

function FBHelpRecordView:tableCellAtIndex( tab, idx )
	if (idx >= self.m_data:count()) then
		return
	end

	local cell = tab:dequeueCell()
	local info = self.m_data:objectAtIndex(idx)
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(info) end
	else
		require "game.brotherhood.FBHelpRecordCell"
		local node = FBHelpRecordCell:create(info)
		node:setTag(666)

		cell = cc.TableViewCell:create()
		cell:addChild(node)
	end

	return cell
end

function FBHelpRecordView:numberOfCellsInTableView( tab )
	return self.m_data:count()
end