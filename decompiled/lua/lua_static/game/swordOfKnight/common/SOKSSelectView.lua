-- @Author: yanwei
-- @Date:   2020-09-25 18:05:01
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-10-13 15:29:59
-- 石中剑 选择生效的位置
local CONST_DATA = Drequire("game.swordOfKnight.models.SwordOfKnightConstData")
local SOKSSelectView = class('SOKSSelectView', PopupBaseView)

function SOKSSelectView:create( pos, heroId )
	local view = SOKSSelectView.new()
	Drequire("game.swordOfKnight.common.SOKSSelectView_ui"):create(view)
	if view:initView(pos, heroId) then
		return view
	end
end

function SOKSSelectView:initView( pos, heroId )
	self:registerTouchFuncs()
	self.control = require('game.swordOfKnight.SwordOfKnightController').getInstance()
	self.sokModel = self.control:getSOKModel()
	self.control.sokSSelectIdx = pos-1

	self.m_pos = pos --默认选中
	self.m_heroId = heroId
	self.m_prosData = {}
	self.m_sokData = {}
	self:createGrideTableView()
	self:createPropsTableView()

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("105260"))
	self.ui.m_propTip:setString(getLang("9700219")) --9700219=点击选择阵法
	return true
end

function SOKSSelectView:createPropsTableView(  )
	-- 属性
	local tableView = cc.TableView:create(self.ui.m_prosList:getContentSize())
	tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_prosList:addChild(tableView)
	self.prosTableView = tableView
end

function SOKSSelectView:cellSizeForTable( tab, idx )
	-- body
	return 580, 40
end

function SOKSSelectView:tableCellAtIndex( tab, idx )
	-- body
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire('game.swordOfKnight.common.SOKSSelectProItem'):create()
	end
	cell:refreshItem(self.m_prosData[idx+1], idx)
	return cell
end

function SOKSSelectView:numberOfCellsInTableView( tab )
	-- body
	return #self.m_prosData
end

function SOKSSelectView:createGrideTableView(  )
	-- 部件
	local delegate = {
		gridAtIndex = function ( tab, idx )
			return self:gridAtIndex(tab, idx)
		end,
		numberOfCellsInTableView = function ( tab )
			return self:numberOfCellsInTableView2(tab)
		end,
		numberOfGridsInCell = function ( tab )
			return self:numberOfGridsInCell(tab)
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

function SOKSSelectView:gridAtIndex( tab, idx )
	local dataIdx = idx+1
	if dataIdx>#self.m_sokData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.swordOfKnight.common.SOKSSelectItem'):create()
	end
	cell:refreshItem(self.m_sokData[dataIdx], idx);
	return cell
end

function SOKSSelectView:numberOfCellsInTableView2(tab)
	return math.ceil(#self.m_sokData/4)
end

function SOKSSelectView:numberOfGridsInCell( tab )
	return 4
end

function SOKSSelectView:gridSizeForTable(tab, idx)
	return 143.5, 140
end

function SOKSSelectView:onTouchBegan( x,y )
    self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
    end
    return true
end

function SOKSSelectView:onTouchMoved(x,y)
    
end

function SOKSSelectView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType ~= 1 then
        self:call("closeSelf")
    end
end

function SOKSSelectView:onClickBack(  )
	self:call("closeSelf")
end

function SOKSSelectView:onClickConfirm(  )
	if self.control.sokSSelectIdx == -1 then
		return
	end
	local cmdManager = self.control:getSOKCmd()
	cmdManager:reqWear(self.m_heroId, self.control.sokSSelectIdx+1)
	self:call("closeSelf")
end

function SOKSSelectView:onWearListS(  )
	-- 石中剑列表
	self.m_sokData = self.sokModel:getWearListS()
	self.m_tableView:reloadData()
	if self.m_pos>-1 then
		self:onCheckItem(self.control.sokSSelectIdx)
	end
end

function SOKSSelectView:onCheckItem( idx )
	-- 选中某一项
	self.control.sokSSelectIdx = idx
	--刷新属性
	self.m_prosData = self.sokModel:getPartSKnightPros(idx+1)
	self.prosTableView:reloadData()
	self.ui.m_propTip:setVisible(false)
end

function SOKSSelectView:onEnter(  )
	gNotifierCenter:listen(CONST_DATA.NOTIFI.SOKWearListS, self.onWearListS, self)
	gNotifierCenter:listen(CONST_DATA.NOTIFI.SOKSSelectIdx, self.onCheckItem, self)
	local cmdManager = self.control:getSOKCmd()
    cmdManager:reqSWearList()
end

function SOKSSelectView:onExit(  )
	gNotifierCenter:ignoreScope(self)
end

return SOKSSelectView