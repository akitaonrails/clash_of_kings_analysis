-- @Author: yanwei
-- @Date:   2020-06-22 19:03:11
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-08-25 17:59:42
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTAuctionOwnCollect = class('FTAuctionOwnCollect', cc.Node)

function FTAuctionOwnCollect:create( contenSize )
	-- body
	local view = FTAuctionOwnCollect.new();
	Drequire('game.formationTrain.auction.FTAuctionOwnCollect_ui'):create(view, 0, contenSize)
	if view:initView() then
		return view
	end
end

function FTAuctionOwnCollect:initView(  )
	self.control = FormationTrainCtr:getInstance()
	self.auctionModel = self.control:getAuctionModel()
	self.m_tableView = nil
	self.m_tableData = nil
	self.ui.m_lblSelect:setString(getLang('6000051'))--6000051 	竞拍战绩
	self.ui.m_bottomTips:setString(getLang("6000030"))--6000030 	提示：点击货架空位进行商品上架
	self:createTableView()
	return true
end

function FTAuctionOwnCollect:createTableView( ... )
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

function FTAuctionOwnCollect:refreshView( ... )
	-- 刷新界面
	local cmd = self.control:getAuctionCmd()
	cmd:reqOwnAuctionCmd()
end

function FTAuctionOwnCollect:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx>#self._tableData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.formationTrain.auction.FTAuctionOwnCollectItem'):create()
	end
	cell:refreshItem(self._tableData[dataIdx], idx);
	return cell
end

function FTAuctionOwnCollect:numberOfCellsInTableView(tab)
	-- 一共多少cell
	return math.ceil(#self._tableData/2)
end

function FTAuctionOwnCollect:numberOfGridsInCell(tab)
	-- 一个cell有几个grade
	return 2
end

function FTAuctionOwnCollect:gridSizeForTable(tab, idx)
	-- 每个grade的size
	return 310, 240
end

function FTAuctionOwnCollect:onClickRecord(  )
	-- 竞拍记录
	local FTAuctionOwnRecord = Drequire('game.formationTrain.auction.FTAuctionOwnRecord')
	local view = FTAuctionOwnRecord:create('AuctionRecord')
	PopupViewController:addPopupView(view)
end

function FTAuctionOwnCollect:onOwnAuction( tbl )
	-- 收到我的竞标
	self._tableData = self.auctionModel:getOwnAuctionData().info
	self.m_tableView:reloadData()
end

function FTAuctionOwnCollect:onCollect(  )
	--收藏
	if self:isVisible() then
		self._tableData = self.auctionModel:getOwnAuctionData().info
		self.m_tableView:reloadData()
	end
end

function FTAuctionOwnCollect:onBuy( tbl )
	-- 购买
	if not self:isVisible() then
		return
	end
	self._tableData = self.auctionModel:getOwnAuctionData().info
	self.m_tableView:reloadData()
end

function FTAuctionOwnCollect:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionOwnAuction, self.onOwnAuction, self)
	gNotifierCenter:listen(Events.FTAuctionCollect, self.onCollect, self)
	gNotifierCenter:listen(Events.FTAuctionBuy, self.onBuy, self)
end

function FTAuctionOwnCollect:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionOwnAuction, self.onOwnAuction, self)
	gNotifierCenter:ignore(Events.FTAuctionCollect, self.onCollect, self)
	gNotifierCenter:ignore(Events.FTAuctionBuy, self.onBuy, self)
end

return FTAuctionOwnCollect