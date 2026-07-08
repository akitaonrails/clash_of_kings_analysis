-- @Author: yanwei
-- @Date:   2020-06-24 14:29:12
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-09-14 15:56:32
-- 上架物品选择界面
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local AuctionType = FormationTrainCtr.AuctionType
local FTAuctionPutOn = class('FTAuctionPutOn', PopupBaseView, FTIconBase)

function FTAuctionPutOn:create(  )
	local view = FTAuctionPutOn.new()
	Drequire('game.formationTrain.auction.FTAuctionPutOn_ui'):create(view, 1)
	if view:initView() then
		return view
	end
end

function FTAuctionPutOn:initView(  )
	--iPhonex适配
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_adaptSpr1:setPositionY(self.ui.m_adaptSpr1:getPositionY()+Cocos_iPhoneXBottomSpace)
		self.ui.m_adaptSpr2:setPositionY(self.ui.m_adaptSpr2:getPositionY()+Cocos_iPhoneXBottomSpace)
		self.ui.m_nodeList:setPositionY(self.ui.m_nodeList:getPositionY()+Cocos_iPhoneXBottomSpace)
		local cSize = self.ui.m_nodeList:getContentSize()
		self.ui.m_nodeList:setContentSize(cc.size(cSize.width, cSize.height-Cocos_iPhoneXBottomSpace))
		self.ui.m_bottomNode:setPositionY(self.ui.m_bottomNode:getPositionY()+Cocos_iPhoneXBottomSpace)
	end

	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	self.auctionModel = self.control:getAuctionModel()
	self.control.clickAuctionPutOnItemPos = nil
	self.dataListAll = self.bagModel:getAuctPutOnItems()
	self.dataObjList = self.dataListAll
	self.selects = {} -- 筛选的列表
	self.selectFTObj = nil --选中的阵法
	self.dataItemList = self.auctionModel:getPutOnItems()

	self.dataList = self.dataObjList

	self.tabTypes = {AuctionType.AuctionFTObj, AuctionType.AuctionItem}
	self.tabTypesConfig = {
		[AuctionType.AuctionFTObj] = {
			tabTitle = getLang('6000101'),--6000101 	阵法交易
			desc = getLang('6000040'),
		},
		[AuctionType.AuctionItem] = {
			tabTitle = getLang('6000102'),--6000102 	天使羽毛
			desc = getLang('6000106'),
		}
	}
	self.tabType = AuctionType.AuctionFTObj

	self.ui.m_titleTxt:setString(getLang('6000039'))--6000039 	上架商品
	self.ui.m_lblRulesTitle:setString(getLang('6000094'))--6000094=上架商品规则：
	self.ui.m_lblRules:setString(getLang('6000040'))--6000040 	"上架商品规则：
	for i,v in ipairs(self.tabTypes) do
		local cfg = self.tabTypesConfig[v]
		CCCommonUtilsForLua:setButtonTitle(self.ui['m_btnTab'..i], cfg.tabTitle)
	end
	self:createTableView()
	self:refreshTab()
	--天使羽毛开关
	self.ui.m_tabNode:setVisible(isFunOpenByKey('angelarmy_Auction'))
	return true
end

function FTAuctionPutOn:refreshTab(  )
	--刷新标签
	for i,v in ipairs(self.tabTypes) do
		self.ui['m_btnTab'..i]:setEnabled(v ~= self.tabType)
	end
	if self.tabType == AuctionType.AuctionFTObj then
		self.dataList = self.dataObjList
		self.ui.m_btnFilter:setVisible(true)
	elseif self.tabType == AuctionType.AuctionItem then
		self.dataList = self.dataItemList
		self.ui.m_btnFilter:setVisible(false)
	end
	self.selectFTObj = nil
	self.control.clickAuctionPutOnItemPos = nil
	self.m_tableView:reloadData()
	self:refreshDetail()
end

function FTAuctionPutOn:createTableView(  )
	self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_nodeList:addChild(self.m_tableView)
end

function FTAuctionPutOn:cellSizeForTable( tab, idx )
	return 640, 156
end

function FTAuctionPutOn:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	if cell then
	else
		local FTListCell = Drequire('game.formationTrain.auction.FTAuctionPutOnCell')
		cell = FTListCell:create()
	end
	local info = self.dataList[idx+1]
	cell:refreshCell(info, idx, self.tabType)
	return cell
end

function FTAuctionPutOn:numberOfCellsInTableView( tab, idx )
	return #self.dataList
end

function FTAuctionPutOn:refreshDetail(  )
	-- 刷新详情
	self.ui.m_detailEmpty:setVisible(false)
	self.ui.m_detailObj:setVisible(false)
	self.ui.m_detailItem:setVisible(false)
	if self.selectFTObj then
		if self.tabType == AuctionType.AuctionFTObj then
			self.ui.m_detailObj:setVisible(true)
			self:setNormalPros({icon = self.ui.m_icon, 
						bg = self.ui.m_kuang_bg, 
						name_pos = self.ui.m_name, 
						ftDes = self.ui.m_fightDes,
						ft = self.ui.m_fight,}, self.selectFTObj)
			--详细属性属性
			local prosNodeName = 'ProsNodeDetail'
			self.ui.m_nodePros:removeChildByName(prosNodeName)
			local prosNode = self:createFTPros(self.selectFTObj, 
				{delay = 10, posx1 = 50, posx2 = 430, marquee = true, include = 'two'}
			)
			self.ui.m_nodePros:addChild(prosNode)
			local prosSize = prosNode:getContentSize()
			prosNode:setPositionY(0-prosSize.height)
			prosNode:setName(prosNodeName)
		elseif self.tabType == AuctionType.AuctionItem then
			self.ui.m_detailItem:setVisible(true)
			local itemId = self.selectFTObj
			CCCommonUtilsForLua:createGoodsIcon(itemId, self.ui.m_picNode1, cc.size(94, 94))
			local toolInfo = ToolController:call("getToolInfoByIdForLua",tonumber(itemId))
			local itemNum = tonumber(toolInfo:call('getCNT'))
			self.ui.m_itemName:setString(toolInfo:call('getName'))
			self.ui.m_numLabel1:setString(CC_CMDITOA(itemNum))
			local desc = toolInfo:getProperty("des")
			self.ui.m_lblDesc:setString(getLang(desc))
		end
	else
		self.ui.m_detailEmpty:setVisible(true)
		local cfg = self.tabTypesConfig[self.tabType]
		self.ui.m_lblRules:setString(cfg.desc)
	end
end

function FTAuctionPutOn:onItemSelect( dataPos )
	-- 选中某个item
	self.control.clickAuctionPutOnItemPos = dataPos
	local ftObj = self.dataList[dataPos.x][dataPos.y]
	if self.selectFTObj ~= ftObj then
		self.selectFTObj = ftObj
		self:refreshDetail()
	end

end

function FTAuctionPutOn:onClickFilter(  )
	-- 筛选
	local view = Drequire('game.formationTrain.bag.FTFilterView'):create('AuctPutOn', self.selects, function ( selects )
		-- 选择的结果
		self.selects = selects;
		self.dataObjList = self.bagModel:getFilterObjs(self.dataListAll, self.selects)
		self.dataList = self.dataObjList
		self.m_tableView:reloadData()
	end)
	PopupViewController:addPopupView(view)
end

function FTAuctionPutOn:onClickSelect(  )
	-- 选择
	if not self.selectFTObj then
		return
	end
	local view = nil
	if self.tabType == AuctionType.AuctionFTObj then
		view = Drequire('game.formationTrain.auction.FTAuctionPutOnInfo'):create(self.selectFTObj)
	elseif self.tabType == AuctionType.AuctionItem then
		view = Drequire('game.formationTrain.auction.FTAuctionPutOnItemInfo'):create({itemId = self.selectFTObj})
	end
	PopupViewController:addPopupView(view)
end

function FTAuctionPutOn:onTabClick1(  )
	self.tabType = self.tabTypes[1]
	self:refreshTab()
end

function FTAuctionPutOn:onTabClick2(  )
	self.tabType = self.tabTypes[2]
	self:refreshTab()
end

function FTAuctionPutOn:onEnter(  )
	gNotifierCenter:listen(Events.FTAuctionPutOnItemSelect, self.onItemSelect, self) --选择某一个Item
end

function FTAuctionPutOn:onExit(  )
	gNotifierCenter:ignore(Events.FTAuctionPutOnItemSelect, self.onItemSelect, self) --选择某一个Item
end

return FTAuctionPutOn