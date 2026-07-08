-- @Author: yanwei
-- @Date:   2020-06-22 18:19:32
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-04 14:29:20
--竞购界面
local Utils = Drequire('game.formationTrain.utils.Utils')
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local AuctionType = FormationTrainCtr.AuctionType
local FTAuctionAll = class('FTAuctionAll', cc.Node)

function FTAuctionAll:create( contenSize )
	-- body
	local view = FTAuctionAll.new();
	Drequire('game.formationTrain.auction.FTAuctionAll_ui'):create(view, 0, contenSize)
	if view:initView() then
		return view
	end
end

function FTAuctionAll:initView(  )
	self.control = FormationTrainCtr:getInstance()
	self.auctionModel = self.control:getAuctionModel()
	self.auctionConfig = self.control:getConfigModel()
	self._selects = {} -- 筛选的
	self._tableData = {}
	self._auctionType = AuctionType.AuctionFTObj
	self._tabTypes = {AuctionType.AuctionFTObj, AuctionType.AuctionItem}
	self.ui.m_bottomTips:setString(getLang("6000011"))--6000011 	提示：点击卡片图标可以查看详情及属性对比
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, getLang('6000101'))--6000101 	阵法交易
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, getLang('6000102'))--6000102 	天使羽毛
	--天使羽毛开关
	self.isOpen = isFunOpenByKey('angelarmy_Auction')
	self.ui.m_tabNode:setVisible(self.isOpen)

	self:createTableView()
	return true
end

function FTAuctionAll:refreshTab(  )
	for i = 1, 2 do
		self.ui['m_btnTab'..i]:setEnabled(self._auctionType ~= self._tabTypes[i])
	end
	self.ui.m_btnFilter:setVisible(isFunOpenByKey('filter_fAuction') and self._auctionType == AuctionType.AuctionFTObj)
	--self.ui.m_btnLuck:setVisible(self._auctionType == AuctionType.AuctionFTObj)
	local cmdManager = self.control:getAuctionCmd()
	cmdManager:reqAuctionAllCmd(0, self._auctionType)
end

function FTAuctionAll:createTableView( ... )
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

function FTAuctionAll:refreshView( ... )
	-- 刷新界面
	self:refreshTab()
	-- 默认点击
	if self.isOpen then
		self:onTabClick2()
	end
end

function FTAuctionAll:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx>#self._tableData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.formationTrain.auction.FTAuctionAllItem'):create()
	end
	cell:refreshItem(self._tableData[dataIdx], idx);
	return cell
end

function FTAuctionAll:numberOfCellsInTableView(tab)
	-- 一共多少cell
	return math.ceil(#self._tableData/2)
end

function FTAuctionAll:numberOfGridsInCell(tab)
	-- 一个cell有几个grade
	return 2
end

function FTAuctionAll:gridSizeForTable(tab, idx)
	-- 每个grade的size
	return 310, 230
end

function FTAuctionAll:onTabClick1( )
	self._auctionType = AuctionType.AuctionFTObj
	self:refreshTab()
end

function FTAuctionAll:onTabClick2( )
	self._auctionType = AuctionType.AuctionItem
	self:refreshTab()
end

function FTAuctionAll:onFilter( selects )
	self._selects = selects
	local strValues = self.auctionModel:convertFilterToStr(selects)
	local cmd = self.control:getAuctionCmd()
	cmd:reqAuctionAllRulesCmd( strValues.position, strValues.group, strValues.quality )
end

function FTAuctionAll:onClickFilter( ... )
	--暂时屏蔽 169042=该功能暂未开启，敬请期待
	-- LuaController:flyHint("", "", getLang("169042"))
	if self._auctionType ~= AuctionType.AuctionFTObj then
		LuaController:flyHint("", "", getLang("169042"))
		return
	end

	--筛选
	self._selects = self.auctionModel:convertFilterToSelects()
	local view = Drequire('game.formationTrain.auction.FTAuctionHelp'):create(self._selects, function ( selects )
		self:onFilter(selects)
	end)
	PopupViewController:addPopupView(view);
end

function FTAuctionAll:onClickRefresh( ... )
	--刷新
	local limit_time = tonumber(self.auctionConfig:getAuctionDataConfig().refresh_period_limit)
	limit_time = limit_time/1000
	local cmdManager = self.control:getAuctionCmd()
	cmdManager:reqAuctionAllCmd(1, self._auctionType)
	Utils.delayBtnEnable(self.ui.m_btnRefresh, limit_time)

	--打点
end

function FTAuctionAll:onClickFTLuck()
	PopupViewController:call("removeAllPopupView")
	self.control:jumpView('luck')
end

function FTAuctionAll:reloadData(  )
	self._tableData = self.auctionModel:getAuctionAllData().info
	self.m_tableView:reloadData()
	self.ui.m_lblEmpty:setVisible(#self._tableData<=0)
end

function FTAuctionAll:onAuctionAll( tbl )
	-- 收到竞购列表
	self:reloadData()
end

function FTAuctionAll:onBuy( tbl )
	-- 购买
	if not self:isVisible() then
		return
	end
	self:reloadData()
end

function FTAuctionAll:onJumpTab(idx)
	-- 跳转到某个页签
	idx = idx or AuctionType.AuctionItem
	if idx ~= self._auctionType then
		self._auctionType = idx
		self:refreshTab()
	end
end

function FTAuctionAll:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionAuctionAll, self.onAuctionAll, self)
	gNotifierCenter:listen(Events.FTAuctionBuy, self.onBuy, self)
	gNotifierCenter:listen(Events.FTAuctionJumpAuctionAll, self.onJumpTab, self)
end

function FTAuctionAll:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionAuctionAll, self.onAuctionAll, self)
	gNotifierCenter:ignore(Events.FTAuctionBuy, self.onBuy, self)
	gNotifierCenter:ignore(Events.FTAuctionJumpAuctionAll, self.onJumpTab, self)
	Utils.removeDelayBtn(self.ui.m_btnRefresh)
end

return FTAuctionAll