-- @Author: yanwei
-- @Date: 2021-03-15 11:39:24
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-15 11:39:24
-- 更换印记界面
local MedalChangeView = class('MedalChangeView', PopupBaseView)

function MedalChangeView:create(medalId)
    local view = MedalChangeView.new()
    Drequire("game.role.newHonor.MedalChangeView_ui"):create(view, 1)
    if view:initView(medalId) then
        return view
    end
end

function MedalChangeView:initView(medalId)
    self:registerTouchFuncs()
    self.control = Drequire('game.role.newHonor.AchievementController'):getInstance()
    self.m_medalId = medalId
    self.m_selectIdx = self.control:getClickMedalIndex() -- 默认选择
    self.m_unlockList = self.control:getEquipmentMedal()
    self.m_tvMedal = self:createTableView(self.ui.m_listNode, cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_tvMedal:reloadData()
    self:checkChangeButton()
    return true
end

function MedalChangeView:checkChangeButton()
    self.ui.m_btnChange:setEnabled(self.m_selectIdx>=1)
end

function MedalChangeView:createTableView( parent, direction )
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

function MedalChangeView:cellSizeForTable( tab, idx )
	return 167, 160
end

function MedalChangeView:tableCellAtIndex( tab, idx )
	local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.role.newHonor.MedalChangeCell'):create(true)
    end
    cell:refreshCell(self.m_unlockList[idx+1], idx, self.m_selectIdx)
	return cell
end

function MedalChangeView:numberOfCellsInTableView( tab, idx )
	return #self.m_unlockList
end

function MedalChangeView:onTouchBegan(x,y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        return true
    end
    return false

end

function MedalChangeView:onTouchMoved()
    -- body
end

function MedalChangeView:onTouchEnded(x,y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        self:call('closeSelf')
    end
end

function MedalChangeView:onClickChange()
    -- 选择
    self.control:reqMedalSave(self.m_medalId, self.m_selectIdx-1)
    self:call('closeSelf')
end

function MedalChangeView:onMedalUnLocking(index)
    -- 印记解锁
    self.m_unlockList = self.control:getEquipmentMedalUnlock()
    self.m_tvMedal:reloadData()
end

function MedalChangeView:onSelectCell(index)
    index = index+1
    if self.m_selectIdx == index then
        return
    end
    self.m_selectIdx = index
    self:checkChangeButton()
    self.m_tvMedal:reloadData()
end

function MedalChangeView:onEnter()
    gNotifierCenter:listen(Events.AchievementMedalUnLocking, self.onMedalUnLocking, self)
    gNotifierCenter:listen(Events.AchievementClickChangeCell, self.onSelectCell, self)
end

function MedalChangeView:onExit()
    gNotifierCenter:ignoreScope(self)
end

return MedalChangeView