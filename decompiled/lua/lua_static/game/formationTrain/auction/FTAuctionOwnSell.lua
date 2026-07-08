-- @Author: yanwei
-- @Date:   2020-06-22 19:02:32
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-15 18:46:20
-- 我的出售
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTAuctionOwnSell = class('FTAuctionOwnSell', cc.Node)

function FTAuctionOwnSell:create( contenSize )
	-- body
	local view = FTAuctionOwnSell.new();
	Drequire('game.formationTrain.auction.FTAuctionOwnSell_ui'):create(view, 0, contenSize)
	if view:initView() then
		return view
	end
end

function FTAuctionOwnSell:initView(  )
	self.control = FormationTrainCtr:getInstance()
	self.auctionModel = self.control:getAuctionModel()
	self.m_tableView = nil
	self._tableData = nil
	self.ui.m_lblSelect:setString(getLang('6000066'))--6000066 	贸易记录
	self.ui.m_bottomTips:setString(getLang("6000055"))--6000055 	提示：如果竞价被超过，想要获得的话请继续加价竞拍
	self:createTableView()
	return true
end

function FTAuctionOwnSell:createTableView( ... )
	--创建Tableview
	local delegate = {
		gridAtIndex = function ( tab, idx )
			return self:gridAtIndex(tab, idx)
		end,
		numberOfCellsInTableView = function ( tab )
			return self:numberOfCellsInTableView(tab)
		end,
		numberOfGridsInCell = function ( tab )
			return self:numberOfGridsInCell()
		end,
		gridSizeForTable = function ( tab, idx )
			return self:gridSizeForTable(tab, idx)
		end
	}
	local contenSize = self.ui.m_nodeList:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(contenSize)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_nodeList:addChild(self.m_tableView)
end

function FTAuctionOwnSell:refreshView( ... )
	-- 刷新界面
	local cmd = self.control:getAuctionCmd()
	cmd:reqOwnSellCmd()
end

function FTAuctionOwnSell:reloadView(  )
	-- 重新刷新界面
	self._tableData = self.auctionModel:getOwnSellList()
	self.m_tableView:reloadData()
end

function FTAuctionOwnSell:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx>#self._tableData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.formationTrain.auction.FTAuctionOwnSellItem'):create()
	end
	cell:refreshItem(self._tableData[dataIdx], idx);
	return cell
end

function FTAuctionOwnSell:numberOfCellsInTableView(tab)
	-- 一共多少cell
	return math.ceil(#self._tableData/3)
end

function FTAuctionOwnSell:numberOfGridsInCell(tab)
	-- 一个cell有几个grade
	return 3
end

function FTAuctionOwnSell:gridSizeForTable(tab, idx)
	-- 每个grade的size
	return 193, 196
end

function FTAuctionOwnSell:onClickRecord( ... )
	-- 卖出记录
	local view = Drequire('game.formationTrain.auction.FTAuctionOwnRecord'):create('SellRecord')
	PopupViewController:addPopupView(view)
end

function FTAuctionOwnSell:onOwnSell( tbl )
	self:reloadView()
end

function FTAuctionOwnSell:onUnlockSell( tbl )
	-- 解锁上架的格子
	self:reloadView()
end

function FTAuctionOwnSell:onOff( tbl )
	-- 下架
	self:reloadView()
end

function FTAuctionOwnSell:onPutOn( tbl )
	-- 上架
	self:reloadView()
end

function FTAuctionOwnSell:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionOwnSell, self.onOwnSell, self)
	gNotifierCenter:listen(Events.FTAuctionUnlockSell, self.onUnlockSell, self)
	gNotifierCenter:listen(Events.FTAuctionOff, self.onOff, self)
	gNotifierCenter:listen(Events.FTAuctionPutOn, self.onPutOn, self)

	if self._tableData then
		--按理消息都是有延迟的，这个时候已经显示了
		-- self:reloadView()
		
		--修复滑动跳转的bug
		self.m_tableView:setTouchEnabled(false)
		self.m_tableView:setTouchEnabled(true)
	end
end

function FTAuctionOwnSell:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionOwnSell, self.onOwnSell, self)
	gNotifierCenter:ignore(Events.FTAuctionUnlockSell, self.onUnlockSell, self)
	gNotifierCenter:ignore(Events.FTAuctionOff, self.onOff, self)
	gNotifierCenter:ignore(Events.FTAuctionPutOn, self.onPutOn, self)
end

return FTAuctionOwnSell