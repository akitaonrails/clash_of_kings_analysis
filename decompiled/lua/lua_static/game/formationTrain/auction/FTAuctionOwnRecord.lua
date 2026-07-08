-- @Author: yanwei
-- @Date:   2020-06-24 11:31:54
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-13 15:34:14
-- 卖出记录和拍卖记录
local ViewType = {
	SellRecord = 'SellRecord',--卖出记录
	AuctionRecord = 'AuctionRecord' --拍卖记录
}
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTAuctionOwnRecord = class('FTAuctionOwnRecord', PopupBaseView)

function FTAuctionOwnRecord:create( tpe )
	local view = FTAuctionOwnRecord.new()
	Drequire("game.formationTrain.auction.FTAuctionOwnRecord_ui"):create(view, 1)
	if view:initView(tpe) then
		return view
	end
end

function FTAuctionOwnRecord:initView( tpe )
	self._tpe = tpe
	self:registerTouchFuncs()
	self.control = FormationTrainCtr:getInstance()

	self:createTableView()

	if tpe == ViewType.SellRecord then
		self.ui.m_titleLabel:setString(getLang("6000033"))--6000033 	卖出记录
	elseif tpe == ViewType.AuctionRecord then
		self.ui.m_titleLabel:setString(getLang("6000051"))--6000051 	竞拍战绩
	end
	return true
end

function FTAuctionOwnRecord:createTableView(  )
	self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_nodeList:addChild(self.m_tableView)
end

function FTAuctionOwnRecord:cellSizeForTable(tab, idx)
	return 570, 120
end

function FTAuctionOwnRecord:tableCellAtIndex(tab, idx)
	local dataIdx = idx + 1
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire('game.formationTrain.auction.FTAuctionOwnRecordCell'):create(self._tpe)
	end
	cell:refreshCell(self._tableData[dataIdx], idx)
	return cell
end

function FTAuctionOwnRecord:numberOfCellsInTableView(tab)
	return #self._tableData
end

function FTAuctionOwnRecord:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function FTAuctionOwnRecord:onTouchMoved( ... )
	-- body
end

function FTAuctionOwnRecord:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_touchNode, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
end

function FTAuctionOwnRecord:onClickClose( ... )
	self:call("closeSelf")
end

function FTAuctionOwnRecord:onSellRecord( tbl )
	-- 出售记录
	self._tableData = tbl.info or {}
	self.m_tableView:reloadData()
end

function FTAuctionOwnRecord:onAuctionRecord( tbl )
	-- 竞拍记录
	self._tableData = tbl.info or {}
	self.m_tableView:reloadData()
end

function FTAuctionOwnRecord:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionOwnSellRecord, self.onSellRecord, self)
	gNotifierCenter:listen(Events.FTAuctionOwnAuctionRecord, self.onAuctionRecord, self)
	local cmd = self.control:getAuctionCmd()
	if self._tpe == ViewType.SellRecord then
		cmd:reqOwnSellRecord()
	elseif self._tpe == ViewType.AuctionRecord then
		cmd:reqOwnAuctionRecord()
	end
end

function FTAuctionOwnRecord:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionOwnSellRecord, self.onSellRecord, self)
	gNotifierCenter:ignore(Events.FTAuctionOwnAuctionRecord, self.onAuctionRecord, self)
end

return FTAuctionOwnRecord