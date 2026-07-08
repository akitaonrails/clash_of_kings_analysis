--[[ 
    领主死斗：战斗列表
    2019.12.17   Awen
 ]]
local FightDeathListView = class("FightDeathListView", function() return PopupBaseView:create() end)
local FightDeathController = require("game.fightDeath.FightDeathController").getInstance()

function FightDeathListView.create()
    local view = FightDeathListView.new()
    Drequire("game.fightDeath.FightDeathListView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function FightDeathListView:initView()
    Dprint("FightDeathListView:initView")
    registerTouchHandler(self)

    self.v_tabIndex = 1
    self.v_tableViewOffset = false
    FightDeathController:reqFightList(self.v_tabIndex - 1, true)
    return true
end

function FightDeathListView:refreshView()
    Dprint('FightDeathListView:refreshView', self.v_tabIndex)

    for i = 1, 3 do
        self.ui["m_btnTab" .. i]:setEnabled(i ~= self.v_tabIndex)
    end
    local _data = FightDeathController.FightList
    if table.isNilOrEmpty(_data[self.v_tabIndex]) then
        self:refreshData()
        return
    end

    if _data[self.v_tabIndex][1] == "empty" then
        self.ui.m_labelEmpty:setVisible(true)
        self.ui.m_tableView:setVisible(false)
    else
        self.ui.m_labelEmpty:setVisible(false)
        self.ui.m_tableView:setVisible(true)

        local _curOffset = self.ui.m_tableView:getContentOffset()
        self.ui:setTableViewDataSource("m_tableView", _data[self.v_tabIndex])
        if self.v_tableViewOffset then
            self.ui.m_tableView:setContentOffset(_curOffset)
        else
            self.v_tableViewOffset = true
        end
    end
end

function FightDeathListView:refreshData()
    FightDeathController:reqFightList(self.v_tabIndex - 1)
end

function FightDeathListView:onEnter()
    registerScriptObserver(self, self.refreshView, "FightDeathListView:refreshView")
    registerScriptObserver(self, self.refreshData, "FightDeathListView:refreshData")
    registerScriptObserver(self, self.onClickBtnClose, "FightDeathListView:onClickBtnClose")
end

function FightDeathListView:onExit()
    unregisterScriptObserver(self, "FightDeathListView:refreshView")
    unregisterScriptObserver(self, "FightDeathListView:refreshData")
    unregisterScriptObserver(self, "FightDeathListView:onClickBtnClose")
end

function FightDeathListView:onClickBtnClose()
    self:closeSelf()
end

function FightDeathListView:onClickBtnTab1()
    self.v_tabIndex = 1
    self.v_tableViewOffset = false
    self:refreshView()
end

function FightDeathListView:onClickBtnTab2()
    self.v_tabIndex = 2
    self.v_tableViewOffset = false
    self:refreshView()
end

function FightDeathListView:onClickBtnTab3()
    self.v_tabIndex = 3
    self.v_tableViewOffset = false
    self:refreshView()
end

-------------------------------------------------------------- 
function FightDeathListView:onTouchBegan(x, y)
    return (not isTouchInsideVis(self.ui.m_sprBg, x, y))
end

function FightDeathListView:onTouchMoved(x, y)
end

function FightDeathListView:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self:onClickBtnClose()
    end
end

return FightDeathListView