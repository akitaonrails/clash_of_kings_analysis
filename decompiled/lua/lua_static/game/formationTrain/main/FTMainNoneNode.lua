-- @Author: yanwei
-- @Date:   2020-01-03 15:16:50
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-06-11 15:05:27
-- 阵法主界面底部 阵法列表
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTIconBase = Drequire('game.formationTrain.main.FTIconBase')
local FTMainNoneNode = class("FTMainNoneNode",cc.Node)
function FTMainNoneNode:create(bottomSize)
    local node = FTMainNoneNode.new()
    Drequire("game.formationTrain.main.FTMainNoneNode_ui"):create(node,0,bottomSize)
	if node:initView() then
		return node
	end
end

function FTMainNoneNode:initView(  )
	self.control = FormationTrainCtr:getInstance()
	self.bagModel = self.control:getBagModel()
	self.dataList = {}
	self:createTableView()
	return true
end

function FTMainNoneNode:createTableView(  )
	self.m_tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_nodeList:addChild(self.m_tableView)
end

function FTMainNoneNode:refreshView( selectPos, selectPage )
	self.selectPos = selectPos
	self.selectPage = selectPage
	self.dataList = self.bagModel:getNotWornItems(self.selectPos)
	--title
	self.ui.m_lblDetail:setString(getLang('9712315', FTIconBase:getArbicNum(selectPos)))--9712315=阵法列表（｛0｝号位置）
	self:updateUI()
end

function FTMainNoneNode:updateUI(  )
	self.m_tableView:reloadData()
	self.ui.m_noneLbl:setVisible(#self.dataList<=0)
end	

function FTMainNoneNode:cellSizeForTable( tab, idx )
	return 640, 150
end

function FTMainNoneNode:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
	if cell then
	else
		local FTListCell = Drequire('game.formationTrain.main.FTListCell')
		cell = FTListCell:create()
	end
	local info = self.dataList[idx+1]
	cell:refreshCell(info, idx)
	return cell
end

function FTMainNoneNode:numberOfCellsInTableView( tab, idx )
	return #self.dataList
end

function FTMainNoneNode:onClickClose(  )
	gNotifierCenter:trigger(Events.FTMainShowBottom, 'FTMainTotalProsNode')
end

function FTMainNoneNode:onClickItem( dataPos )
	local ftObj = self.dataList[dataPos.x][dataPos.y]
	local FTDetailView = Drequire('game.formationTrain.main.FTDetailView')
	local view = FTDetailView:create(ftObj, {btn1 = {title = getLang('9711886'), close = true, callBack = function ( ... )
		self:onWear(ftObj)
	end}, title = getLang('9711886')})
	PopupViewController:addPopupView(view)
end

function FTMainNoneNode:onWear( ftObj )
	local cmdManager = self.control:getCmdManager()
	cmdManager:reqFormationTrainMount(ftObj.uuid, self.selectPage)
end

function FTMainNoneNode:onEnter()
	gNotifierCenter:listen(Events.FTListItemSelect, self.onClickItem, self) --选择某一个Item
end

function FTMainNoneNode:onExit()
	gNotifierCenter:ignore(Events.FTListItemSelect, self.onClickItem, self)
end

return FTMainNoneNode