-- 领主详情 战斗资料node
local RoleInfoAbilityInfoNode = class("RoleInfoAbilityInfoNode", cc.Layer)

local CellSize = {
	{640, 46},
	{640, 40},
    {640, 40},
}

local tabTitleHeight = 60
local RoleInfoAbilityInfoController = require("game.RoleInfo.RoleInfoAbilityInfoController").getInstance()

function RoleInfoAbilityInfoNode:create(param)
    local node = RoleInfoAbilityInfoNode.new()
    Drequire("game.RoleInfo.RoleInfoAbilityInfoNode_ui"):create(node, 0)
    node:initNode(param)
    return node
end

function RoleInfoAbilityInfoNode:initNode(param)
    self.m_tab = 0
    self.data = {}
    local parent = param.parent
    self.m_info = param.m_info
    self.uid = self.m_info:getProperty("uid")
    self.isSelf = self.uid == utils.getSelfUid()
    parent:addChild(self)
    self:setAnchorPoint(ccp(0, 0))
    self:setContentSize(parent:getContentSize())
    if self.isSelf then
        self.ui.m_nodeList:setContentSize(CCSize(parent:getContentSize().width, parent:getContentSize().height - tabTitleHeight))
        self.ui.m_newNode:setPositionY(parent:getContentSize().height - tabTitleHeight/2)
    else
        self.ui.m_newNode:setVisible(false)
        self.ui.m_nodeList:setContentSize(parent:getContentSize())
    end
    self.ui.m_nodeList:setPositionY(parent:getContentSize().height - tabTitleHeight)
    
    self:createTableView()
    RoleInfoAbilityInfoController:getAllData(self.m_info)
    self:setViewByTab(1)
end

function RoleInfoAbilityInfoNode:createTableView()
    self.tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
    self.tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.tableView:setDelegate()
    self.tableView:registerScriptHandler(function(table, idx) return self:cellSizeForTable(table, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.tableView:registerScriptHandler(function(table, idx) return self:tableCellAtIndex(table, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.tableView:registerScriptHandler(function(table) return self:numberOfCellsInTableView(table) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_nodeList:addChild(self.tableView)
    
end

function RoleInfoAbilityInfoNode:cellSizeForTable(table, idx)
	if self.data[idx + 1] then
		local cellType = self.data[idx + 1].cellType
		
		local width, height = unpack(CellSize[cellType] or {0, 0})
		return width, height
    end
    return 0, 0
end

function RoleInfoAbilityInfoNode:tableCellAtIndex(table, idx)
	idx = idx + 1
	if (idx > #self.data) then
		return nil
	end

	local cell = table:dequeueCell()
	local data = self.data[idx]
	if cell then
		cell:refreshCell(data, idx)
	else
		cell = Drequire("game.RoleInfo.RoleCellLua"):create(data, idx)
	end

	return cell
end

function RoleInfoAbilityInfoNode:numberOfCellsInTableView(table)
	return #self.data
end

function RoleInfoAbilityInfoNode:refreshView()
    if self.m_tab == 1 then
        local m_allData = RoleInfoAbilityInfoController:getAllDatas()
        self.data = m_allData[self.m_tab] or {}
        self.tableView:reloadData()
    end
end

function RoleInfoAbilityInfoNode:onEnter()
    registerScriptObserver(self, self.refreshView, 'RoleInfoAbilityInfo.refreshAllData')
end

function RoleInfoAbilityInfoNode:onExit()
    unregisterScriptObserver(self,  "RoleInfoAbilityInfo.refreshAllData")
end

function RoleInfoAbilityInfoNode:setViewByTab(tab)
    if self.m_tab == tab then
        return
    end
    self.m_tab = tab
    self.ui.m_btnDetailBg:setVisible(tab == 1)
    self.ui.m_btnAbilityBg:setVisible(tab == 2)
    local m_allData = RoleInfoAbilityInfoController:getAllDatas()
    self.data = m_allData[tab] or {}
    self.tableView:reloadData()
end

function RoleInfoAbilityInfoNode:onDetailClick(pSender, event)
    self:setViewByTab(1)
end

function RoleInfoAbilityInfoNode:onAbilityClick(pSender, event)
	self:setViewByTab(2)
end

return RoleInfoAbilityInfoNode