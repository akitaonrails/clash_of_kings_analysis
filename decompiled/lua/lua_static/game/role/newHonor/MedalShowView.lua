-- @Author: yanwei
-- @Date: 2021-03-15 17:58:17
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-15 17:59:40
-- 个人信息中的展示列表
local MedalShowView = class('MedalShowView', CCNode)

function MedalShowView:create(unLockMedal)
    CCLoadSprite:call("loadDynamicResourceByName", "WallOfHonor_face")
    CCLoadSprite:call("loadDynamicResourceByName", "medal")
    local view = MedalShowView.new()
    Drequire("game.role.newHonor.MedalShowView_ui"):create(view, 1)
    if view:initView(unLockMedal) then
        return view
    end
end

function MedalShowView:initView(unLockMedal)
    self.m_selectIdx = -1 -- 默认选择
    self.control = Drequire('game.role.newHonor.AchievementController'):getInstance()
    self.m_unlockList = self.control:getOtherEquipmentMedal(unLockMedal)
    self.m_tvMedal = self:createTableView(self.ui.m_listNode, cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_tvMedal:reloadData()
    if #self.m_unlockList<=3 then
        self.m_tvMedal:setTouchEnabled(false)
        self.ui.m_listNode:setPositionX((3-#self.m_unlockList)*167/2)
    end
    self.ui.m_noMedalLable:setVisible(#self.m_unlockList<=0)
    return true
end

function MedalShowView:createTableView(parent, direction)
    local tableView = cc.TableView:create(parent:getContentSize())
    tableView:setDirection(direction or cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    parent:addChild(tableView)
    return tableView
end

function MedalShowView:cellSizeForTable(tab, idx)
    return 167, 160
end

function MedalShowView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.role.newHonor.MedalChangeCell'):create()
    end
    cell:refreshCell(self.m_unlockList[idx + 1], idx, self.m_selectIdx)
    return cell
end

function MedalShowView:numberOfCellsInTableView(tab, idx)
    return #self.m_unlockList
end

function MedalShowView:onMedalUnLocking(index)
    -- 印记解锁
    
end

function MedalShowView:onSelectCell(index)
    index = index + 1
    if self.m_selectIdx == index then
        return
    end
    self.m_selectIdx = index
    self.m_tvMedal:reloadData()
end

function MedalShowView:onEnter()

end

function MedalShowView:onExit()

end

return MedalShowView
