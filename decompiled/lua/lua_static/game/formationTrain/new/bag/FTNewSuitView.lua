-- @Author: haoyanwei
-- @Date:   2021-01-04 14:36:11
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-04 15:39:18
-- 套装属性
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local Utils = Drequire('game.formationTrain.utils.Utils')
local FTNewSuitView = class('FTNewSuitView', function()
    return PopupBaseView:create()
end)

function FTNewSuitView:create(  )
	local view = FTNewSuitView.new()
	Drequire("game.formationTrain.new.bag.FTNewSuitView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function FTNewSuitView:initView(  )
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	self.configModel = self.control:getConfigModel()
	self.suitList = self.bagModel:getBagSuitItems()
	self.bagSuitSelects = {}--选中的展开
	self.m_tvSuit = self:createTableView(self.ui.m_nodeList)
	self:updateSuit(true)
	return true
end

function FTNewSuitView:updateSuit( clear )
	-- 阵法套装
	self.bagSuitObjs = self.bagModel:getBagSuitObjs()--每个兵种对应的阵法球
	if clear then
		self.m_tvSuit:reloadData()
	else
		Utils.reloadData(self.m_tvSuit)
	end
end

function FTNewSuitView:createTableView( parent )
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

function FTNewSuitView:cellSizeForTable( tab, idx )
	local objs = self.bagSuitObjs[idx+1]
	if not self.bagSuitSelects[idx] or not objs then
		return 640, 204
	else
		local row = math.floor((#objs-1)/4)+1 --几行
		return 640, 204 + row*140+20
	end
end

function FTNewSuitView:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	if not cell then
		local FTNewSuitCell = Drequire('game.formationTrain.new.bag.FTNewSuitCell')
		cell = FTNewSuitCell:create(self.bagSuitSelects)
	end
	local info = self.suitList[idx+1]
	cell:refreshCell(info, idx, self.bagSuitObjs[idx+1])
	return cell
end

function FTNewSuitView:numberOfCellsInTableView( tab, idx )
	return #self.suitList
end

function FTNewSuitView:onClickClose(  )
	PopupViewController:call("removePopupView", self)
end

function FTNewSuitView:onClickSuitDetail( ... )
	-- 套装中的展开
	self:updateSuit()
end

function FTNewSuitView:onEnter(  )
	gNotifierCenter:listen(Events.FTBagSuitDetailSelect, self.onClickSuitDetail, self) --套装中的展开
end

function FTNewSuitView:onExit(  )
	gNotifierCenter:ignoreScope(self)
end

return FTNewSuitView