-- pve兑换模块二级界面
local NUM_CELLS = 4
local CELL_WIDTH = 150
local CELL_HEIGHT = 120
local EquipQuery = PveEquipmentMgr.getInstance():getEquipQuery()
local PVEBuildExchangeSubView = class("PVEBuildExchangeSubView", cc.Layer)

function PVEBuildExchangeSubView:create(data, viewSize, mainNode, name)
    local view = PVEBuildExchangeSubView.new()
    CCLoadSprite:doResourceByCommonIndex(308,true)
    Drequire("game.PVE2023.PVEBuild.View.PVEBuildExchangeSubView_ui"):create(view, 0, viewSize)
    if view:initView(data, mainNode, name) then
        return view
    end
    return false
end

function PVEBuildExchangeSubView:initView(data, mainNode, name)
    self.mainNode = mainNode
    self.allNeedItems = data.needItems
    self.selectIndex = 0
    self.m_data1 = self.allNeedItems[self.selectIndex] or {}
    self.m_data2 = data.getReward or {}
    self.ui.m_titleTxt1:setString(getLang(name))
    self.ui.m_titleTxt2:setString(getLang("52631081"))
    self.ui.m_titleTxt3:setString(getLang("52631082"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang("52512577"))
    
    self.ui.m_lblDes:setVisible(self.selectIndex == 0)
    self:initTableView()
	return true
end

function PVEBuildExchangeSubView:setSelectedIndex(index)
    self.selectIndex = index
    self.ui.m_lblDes:setVisible(self.selectIndex == 0)
    self:removeChildByName('pop_descNode')
    self.m_data1 = self.allNeedItems[index] or {}
    self.m_tableView1:reloadData()
    local offest = self.m_tableView2:getContentOffset()
    self.m_tableView2:reloadData()
    if offest.y <= 0 then
        self.m_tableView2:setContentOffset(cc.p(offest.x,offest.y))
    end

    local enough = self.m_data1 and #self.m_data1 > 0
    for k, v in ipairs(self.m_data1) do
        local curNum = 0
        if v.type == 5 then
            curNum = EquipQuery:getEquipNumById(tostring(v.itemId), true)
        else
            curNum = utils.getItemNum(v.itemId)
        end
        enough = enough and (curNum >= atoi(v.num))
    end

    self.totalTimes = self.m_data2[index].curValue
    self.ui.m_btnConfirm:setEnabled((self.totalTimes > 0 or self.totalTimes == -1) and enough)
    if self.totalTimes ~= 2147483647 and self.totalTimes ~= -1 then
        self.ui.m_lblTotal:setString(getLang("52631179", self.totalTimes))
    else
        self.ui.m_lblTotal:setString("")
    end
end

function PVEBuildExchangeSubView:onEnter()
    
end

function PVEBuildExchangeSubView:onExit()
    
end

function PVEBuildExchangeSubView:onClickClose()
    self.mainNode:isOpenSubView(false)
    self:removeFromParent()
end

function PVEBuildExchangeSubView:onClickConfirm()
	if self.selectIndex > 0 then
        gNotifierCenter:trigger("PVEBuildExchangeView:updateView", self.selectIndex)
    end
    self:onClickClose()
end

function PVEBuildExchangeSubView:initTableView()
	local delegate1 = {}
    delegate1.gridAtIndex = function(tab, idx) return self:gridAtIndex1(tab, idx) end
    delegate1.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView1(tab) end
    delegate1.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell1(tab) end
    delegate1.gridSizeForTable = function(tab, idx) return self:gridSizeForTable1(tab, idx) end

    self.ui.m_listNode1:removeAllChildren()
    local size = self.ui.m_listNode1:getContentSize()
    self.m_tableView1 = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView1:setDelegate(delegate1)
    self.m_tableView1:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_tableView1:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode1:addChild(self.m_tableView1)

    local delegate2 = {}
    delegate2.gridAtIndex = function(tab, idx) return self:gridAtIndex2(tab, idx) end
    delegate2.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView2(tab) end
    delegate2.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell2(tab) end
    delegate2.gridSizeForTable = function(tab, idx) return self:gridSizeForTable2(tab, idx) end

    self.ui.m_listNode2:removeAllChildren()
    local size = self.ui.m_listNode2:getContentSize()
    self.m_tableView2 = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView2:setDelegate(delegate2)
    self.m_tableView2:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView2:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode2:addChild(self.m_tableView2)

    self.m_tableView1:reloadData()
    self.m_tableView2:reloadData()
end

function PVEBuildExchangeSubView:gridAtIndex1(tab, idx)
    if table.isNilOrEmpty(self.m_data1) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.m_data1 then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.PVE2023.PVEBuild.View.PVEBuildExchangeCell"):create()
    end
    local params = {
        parentIns = self,
        data = self.m_data1[luaIdx],
        canSelect = 0,
        showOwnNum = 1,
        showDetail = true,
    } 
    cell:refreshCell(params, idx)
    return cell
end

function PVEBuildExchangeSubView:numberOfCellsInTableView1()
    return (self.m_data1 and #self.m_data1 ~= 0) and #self.m_data1 or 1
end

function PVEBuildExchangeSubView:gridAtIndex2(tab, idx)
    if table.isNilOrEmpty(self.m_data2) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.m_data2 then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.PVE2023.PVEBuild.View.PVEBuildExchangeCell"):create() 
    end
    local params = {
        parentIns = self,
        data = self.m_data2[luaIdx],
        canSelect = 1,
        isSelected = self.selectIndex == luaIdx,
        showOwnNum = 0,
        showDetail = true,
    } 
    cell:refreshCell(params, idx)
    return cell
end

function PVEBuildExchangeSubView:numberOfCellsInTableView2()
    return (self.m_data2 and #self.m_data2 ~= 0) and math.ceil(#self.m_data2 / NUM_CELLS) or 1
end

function PVEBuildExchangeSubView:numberOfGridsInCell1()
    return 1
end

function PVEBuildExchangeSubView:numberOfGridsInCell2()
    return NUM_CELLS
end

function PVEBuildExchangeSubView:gridSizeForTable1(tab, idx)
    return CELL_WIDTH - 20, CELL_HEIGHT
end

function PVEBuildExchangeSubView:gridSizeForTable2(tab, idx)
    return CELL_WIDTH, CELL_HEIGHT
end

return PVEBuildExchangeSubView