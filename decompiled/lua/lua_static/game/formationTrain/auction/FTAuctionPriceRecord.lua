-- @Author: yanwei
-- @Date:   2020-06-23 16:54:18
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-26 20:36:39
-- 出价记录
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTAuctionPriceRecord = class('FTAuctionPriceRecord', PopupBaseView)

function FTAuctionPriceRecord:create( info )
	local view = FTAuctionPriceRecord.new()
	Drequire("game.formationTrain.auction.FTAuctionPriceRecord_ui"):create(view, 1)
	if view:initView(info) then
		return view
	end
end

function FTAuctionPriceRecord:initView( info )
	self:registerTouchFuncs()
	self.control = FormationTrainCtr:getInstance()
	self.info = info
	self._tableData = nil

	self.ui.m_titleLabel:setString(getLang('6000012'))--6000012 	出价记录
	self.ui.m_pLabelName:setString(getLang('6000013'))--6000013 	出价玩家
	self.ui.m_pLabelPrice:setString(getLang('6000014'))--6000014 	出价金额
	self.ui.m_pLabelTime:setString(getLang('6000015'))--6000015 	出价时间
	self:createTableView()
	return true
end

function FTAuctionPriceRecord:createTableView(  )
	self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_nodeList:addChild(self.m_tableView)
end

function FTAuctionPriceRecord:cellSizeForTable(tab, idx)
	return 300, 70
end

function FTAuctionPriceRecord:tableCellAtIndex(tab, idx)
	local dataIdx = idx + 1
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire('game.formationTrain.auction.FTAuctionPriceRecordCell'):create()
	end
	cell:refreshCell(self._tableData[dataIdx], idx)
	return cell
end

function FTAuctionPriceRecord:numberOfCellsInTableView(tab)
	return #self._tableData
end

function FTAuctionPriceRecord:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function FTAuctionPriceRecord:onTouchMoved( ... )
	-- body
end

function FTAuctionPriceRecord:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_touchNode, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
end

function FTAuctionPriceRecord:onClickClose( ... )
	self:call("closeSelf")
end

function FTAuctionPriceRecord:onPriceRecord( tbl )
	-- 出价记录
	self._tableData = tbl.info or {}
	self.m_tableView:reloadData()
end

function FTAuctionPriceRecord:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionPriceRecord, self.onPriceRecord, self)
	local cmd = self.control:getAuctionCmd()
	cmd:reqPriceRecordCmd(self.info.uuid)
end

function FTAuctionPriceRecord:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionPriceRecord, self.onPriceRecord, self)
end

return FTAuctionPriceRecord