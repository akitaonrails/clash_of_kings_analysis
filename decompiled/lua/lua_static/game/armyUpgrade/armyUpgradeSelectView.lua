local armyUpgradeSelectView = class("armyUpgradeSelectView", function()
    return PopupBaseView:create()
end
)
armyUpgradeSelectView.__index = armyUpgradeSelectView
------------------------------------------ armyUpgradeSelectView Start --------------------------------------------
function armyUpgradeSelectView:create(sourceObj)
    dump("armyUpgradeSelectView:create")
    local view = armyUpgradeSelectView.new()
    Drequire("game.armyUpgrade.armyUpgradeSelectView_ui"):create(view, 0)
    if view:initView(sourceObj) == false then
        return nil
    end
    return view
end

function armyUpgradeSelectView:initView(sourceObj)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.m_sourceObj = sourceObj
    self:refreshData()
    self.ui.m_titleLabel:setString(getLang("105149"))
    return true
end

function armyUpgradeSelectView:onEnter()
    dump("armyUpgradeSelectView:onEnter")
    registerScriptObserver(self, self.refreshSelect, "ArmyUpgrade_select_back")
end

function armyUpgradeSelectView:onExit()
    dump("armyUpgradeSelectView:onExit")
    unregisterScriptObserver(self, "ArmyUpgrade_select_back")
end

function armyUpgradeSelectView:refreshData(  )
    self.ui:setTableViewDataSource("m_listTableView", self.m_sourceObj)
end

function armyUpgradeSelectView:onTouchBegan(x, y)
    -- if not touchInside(self.ui.m_touchNode, x, y) then
    --     self:call("closeSelf")
    -- end
    return true
    
end

function armyUpgradeSelectView:onTouchMoved(x, y)
end

function armyUpgradeSelectView:onTouchEnded(x, y)
end

function armyUpgradeSelectView:onCloseButtonClick(  )
    self:call("closeSelf")
end

function armyUpgradeSelectView:refreshSelect()
    self:onCloseButtonClick()
end


return armyUpgradeSelectView
