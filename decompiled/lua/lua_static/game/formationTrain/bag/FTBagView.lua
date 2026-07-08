-- @Author: haoyanwei
-- @Date:   2020-02-11 14:11:54
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-06-11 14:25:35
--阵法背包界面
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTDetailView = Drequire('game.formationTrain.main.FTDetailView')
local FTChangeView = Drequire('game.formationTrain.main.FTChangeView')
local FTBagView = class('FTBagView', function()
    return PopupBaseView:create()
end)
FTBagView.__index = FTBagView

function FTBagView:create( ... )
	CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
	local view = FTBagView.new()
	Drequire("game.formationTrain.bag.FTBagView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function FTBagView:initView(  )
	--适配
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_nodeBottom, NODEPOS_X.BOTTOM)
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_nodeList, NODEPOS_X.CENTER)

	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	self.configModel = self.control:getConfigModel()
	self.selects = {}--筛选条件
	self.m_dataPos = nil --选中的item的下表
	self.m_tabIdx = 1 --当前选中的标签页
	self.bagSuitSelects = {}--选中的展开
	self.suitList = self.bagModel:getBagSuitItems()
	self.bagMax = self.configModel:getBagMax()
	return true
end

function FTBagView:updateTab( ... )
	-- body
	if self.m_tabIdx == 1 then
		self:updateTotal(true)
		self.ui.m_btnTotal:setEnabled(false)
		self.ui.m_btnSuit:setEnabled(true)
		self.ui.m_nodeTotal:setVisible(true)
		self.ui.m_nodeSuit:setVisible(false)
	else
		self:updateSuit(true)
		self.ui.m_btnTotal:setEnabled(true)
		self.ui.m_btnSuit:setEnabled(false)
		self.ui.m_nodeTotal:setVisible(false)
		self.ui.m_nodeSuit:setVisible(true)
	end
end

function FTBagView:updateTotal( clear )
	-- 阵法总览
	--top
	self.ui.m_lblTotalNum:setString(getLang('9711879', table.concat({'(', self.totalNum, '/', self.bagMax, ')'}, '')))--9711879=全部{0}
	--list
	self.m_tvTotal = self:createTableView(self.m_tvTotal, self.ui.m_nodeList)
	if clear then
		self.m_tvTotal:reloadData()
	else
		self:reloadData(self.m_tvTotal)
	end
end

function FTBagView:updateSuit( clear )
	-- 阵法套装
	self.bagSuitObjs = self.bagModel:getBagSuitObjs()--每个兵种对应的阵法球
	self.m_tvSuit = self:createTableView(self.m_tvSuit, self.ui.m_nodeListSuit)
	if clear then
		self.m_tvSuit:reloadData()
	else
		self:reloadData(self.m_tvSuit)
	end
end

function FTBagView:createTableView( tableView, parent )
	if tableView then
		return tableView
	end
	tableView = cc.TableView:create(parent:getContentSize())
	tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	parent:addChild(tableView)
	return tableView
end

function FTBagView:reloadData( tv )
	-- 刷新tableview
	local originOffset = tv:getContentOffset()
	local originMinOffSet = tv:minContainerOffset()
    tv:reloadData()
    if originOffset then 
        local maxOffset = tv:maxContainerOffset()
        local minOffset = tv:minContainerOffset()
        local h = minOffset.y-originMinOffSet.y
        originOffset.y = originOffset.y+h
        
        if originOffset.x > maxOffset.x then originOffset.x = maxOffset.x end
        if originOffset.y > maxOffset.y then originOffset.y = maxOffset.y end
        if originOffset.x < minOffset.x then originOffset.x = minOffset.x end
        if originOffset.y < minOffset.y then originOffset.y = minOffset.y end
        
        tv:setContentOffset(originOffset) 
    end
end

function FTBagView:cellSizeForTable( tab, idx )
	if tab == self.m_tvTotal then
		return 640, 150
	else
		local objs = self.bagSuitObjs[idx+1]
		if not self.bagSuitSelects[idx] or not objs then
			return 640, 204
		else
			local row = math.floor((#objs-1)/4)+1 --几行
			return 640, 204 + row*140+20
		end
	end
end

function FTBagView:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	if tab == self.m_tvTotal then
		if not cell then
			local FTListCell = Drequire('game.formationTrain.bag.FTBagCell')
			cell = FTListCell:create()
		end
		local info = self.totalList[idx+1]
		cell:refreshCell(info, idx)
	else
		if not cell then
			local FTBagSuitCell = Drequire('game.formationTrain.bag.FTBagSuitCell')
			cell = FTBagSuitCell:create(self.bagSuitSelects)
		end
		local info = self.suitList[idx+1]
		cell:refreshCell(info, idx, self.bagSuitObjs[idx+1])
	end
	return cell
end

function FTBagView:numberOfCellsInTableView( tab, idx )
	if tab == self.m_tvTotal then
		return #self.totalList
	else
		return #self.suitList
	end
end

function FTBagView:onFilter( selects )
	-- 筛选
	self.selects = selects
	self.totalList, self.totalNum = self.bagModel:getFilterObjs(self.dataList, self.selects)
	self:updateTotal()
end

function FTBagView:onClickTotal( ... )
	-- 阵法总览
	self.m_tabIdx = 1
	self:updateTab()
end

function FTBagView:onClickSuit( ... )
	-- 阵法套装
	self.m_tabIdx = 2
	self:updateTab()
end

function FTBagView:onClickLockAll( ... )
	-- 一键锁定 附加属性值最高
	local dialog = YesNoDialog:call("showYesDialog", getLang('9711903'),false,cc.CallFunc:create(function() 
		local uuids = self.bagModel:getExtMaxUuids(self.totalList)
		if uuids then
			Dprint('uuids---',uuids)
			local cmdManager = self.control:getCmdManager()
			cmdManager:reqFormationTrainLockBatch(uuids)
		else
		end
	end ), false)
	
end

function FTBagView:onClickFilter( ... )
	-- 筛选
	local FTFilterView = Drequire('game.formationTrain.bag.FTFilterView')
	local view = FTFilterView:create('Bag', self.selects, function ( selects )
		self:onFilter(selects)
	end)
	PopupViewController:addPopupView(view)
end

function FTBagView:onClickBreakAll( ... )
	-- 全部分解
	local FTBreakAllView = Drequire('game.formationTrain.bag.FTBreakAllView')
	local view = FTBreakAllView:create(self.totalList)
	PopupViewController:addPopupView(view)
end

function FTBagView:onClickWear( ... )
	-- 去穿戴
	local FTMainView = Drequire('game.formationTrain.main.FTMainView')
	local view = FTMainView:create()
	PopupViewController:addPopupInView(view, false)
end

function FTBagView:onClickItem( dataPos )
	self.m_dataPos = dataPos
	local ftObj = self.totalList[dataPos.x][dataPos.y]
	local view = FTDetailView:create(ftObj, {btn1 = {title = getLang('9711887'), close = false, callBack = function ( _ftObj )
		--分解
		local group = _ftObj.baseConfig.group
		local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
		local name = FTIconBase:getFTName(group)
		--9711869=是否确定分解{0}？
		YesNoDialog:show(getLang('9711869', getLang(name)), function ( ... )
			local cmdManager = self.control:getCmdManager()
			cmdManager:reqFormationTrainBreak(_ftObj.uuid)
		end)
	end}, btn2 = {title = getLang('9711838'), close = true, callBack = function ( _ftObj )
		--合成
		if not self.control:canMerge(_ftObj) then
			return;
		end
		if not self.control:checkLastMerge() then
			local view = FTChangeView:create(_ftObj, 'merge')
			PopupViewController:addPopupInView(view)
		end
	end}, title = getLang('9711885')})
	view:showArrow(self.totalList)
	PopupViewController:addPopupView(view)
end

function FTBagView:onClickSuitDetail( ... )
	-- 套装中的展开
	self:updateSuit()
end

function FTBagView:onBreak( goods, uuid )
	-- 分解
	if self.m_tabIdx == 1 then
		self.dataList = self.bagModel:getBagItems()
		self.totalList, self.totalNum = self.bagModel:getFilterObjs(self.dataList, self.selects)
		self:updateTotal()
	else
		self:updateSuit()
	end
	local FTRewardView = Drequire('game.formationTrain.common.FTRewardView')
	local view = FTRewardView:create(goods)
	PopupViewController:addPopupView(view)
end

function FTBagView:onBreakBatch( goods,uuid )
	-- 批量分解
	self.dataList = self.bagModel:getBagItems()
	self.totalList, self.totalNum = self.bagModel:getFilterObjs(self.dataList, self.selects)
	self:updateTotal()

	local FTRewardView = Drequire('game.formationTrain.common.FTRewardView')
	local view = FTRewardView:create(goods)
	PopupViewController:addPopupView(view)
end

function FTBagView:onLockBatch(  )
	-- 一键锁定
	self:updateTotal()
end

function FTBagView:onEnter( ... )
	gNotifierCenter:listen(Events.FTBagItemSelect, self.onClickItem, self) --选择某一个Item
	gNotifierCenter:listen(Events.FTBagSuitDetailSelect, self.onClickSuitDetail, self) --套装中的展开
	gNotifierCenter:listen(Events.FormationTrainBreak, self.onBreak, self)
	gNotifierCenter:listen(Events.FormationTrainBreakBatch, self.onBreakBatch, self)
	gNotifierCenter:listen(Events.FormationTrainLockBatch, self.onLockBatch, self)
	--重新刷新界面
	self.dataList = self.bagModel:getBagItems()
	self.totalList, self.totalNum = self.bagModel:getFilterObjs(self.dataList, self.selects)
	self:updateTab()
end

function FTBagView:onExit( ... )
	gNotifierCenter:ignore(Events.FTBagItemSelect, self.onClickItem, self)
	gNotifierCenter:ignore(Events.FTBagSuitDetailSelect, self.onClickSuitDetail, self)
	gNotifierCenter:ignore(Events.FormationTrainBreak, self.onBreak, self)
	gNotifierCenter:ignore(Events.FormationTrainBreakBatch, self.onBreakBatch, self)
	gNotifierCenter:ignore(Events.FormationTrainLockBatch, self.onLockBatch, self)
end

return FTBagView