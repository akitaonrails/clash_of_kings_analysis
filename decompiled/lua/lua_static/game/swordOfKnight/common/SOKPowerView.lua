-- @Author: haoyanwei
-- @Date:   2020-10-13 16:40:47
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-10-14 11:48:22
-- 骑士之剑战斗力展示
local SOKPowerView = class('SOKPowerView', PopupBaseView)

function SOKPowerView:create( tpe, pos )
	local view = SOKPowerView.new()
	Drequire("game.swordOfKnight.common.SOKPowerView_ui"):create(view)
	if view:initView(tpe, pos) then
		return view
	end
end

function SOKPowerView:initView( tpe, pos )
	self.control = require('game.swordOfKnight.SwordOfKnightController').getInstance()
	self.sokModel = self.control:getSOKModel()
	self.tpe = tpe --1石中剑
	self.pos = pos --剑的位置
	self.data = self.sokModel:getPowerInfo(tpe, pos)
	local wearList = self.sokModel:getWearListS()
	local posData = wearList[tonumber(pos)] or {}
	self.nowLevle = posData.level --当前等级
	self:createTableView()
	self.tableView:reloadData()

	local IconS = Drequire('game.swordOfKnight.main.SwordPartIconS')
	self.ui.m_titleText:setString(getLang(IconS:getItemName(pos)))
	return true
end

function SOKPowerView:createTableView(  )
	-- 属性
	local tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
	tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_infoList:addChild(tableView)
	self.tableView = tableView
end

function SOKPowerView:cellSizeForTable(tab, idx)
	-- body
	return 580, 40
end

function SOKPowerView:tableCellAtIndex(tab, idx)
	-- body
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire('game.swordOfKnight.common.SOKPowerCell'):create(self.nowLevle)
	end
	cell:refreshCell(self.data[idx+1], idx)
	return cell
end

function SOKPowerView:numberOfCellsInTableView(tab, idx)
	-- body
	return #self.data
end

function SOKPowerView:onClickClose( ... )
	self:call("closeSelf")
end

return SOKPowerView