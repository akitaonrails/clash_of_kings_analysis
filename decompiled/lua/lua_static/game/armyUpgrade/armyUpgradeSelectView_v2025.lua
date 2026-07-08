local armyUpgradeSelectView_v2025 = class("armyUpgradeSelectView_v2025", function()
    return PopupBaseView:create()
end
)
armyUpgradeSelectView_v2025.__index = armyUpgradeSelectView_v2025
------------------------------------------ armyUpgradeSelectView_v2025 Start --------------------------------------------
function armyUpgradeSelectView_v2025:create(sourceObj)
    dump("armyUpgradeSelectView_v2025:create")
    CCLoadSprite:call("loadDynamicResourceByName", "SoldierRecruitment_slow_face")
    local view = armyUpgradeSelectView_v2025.new()
    Drequire("game.armyUpgrade.armyUpgradeSelectView_v2025_ui"):create(view, 0)
    if view:initView(sourceObj) == false then
        return nil
    end
    return view
end

function armyUpgradeSelectView_v2025:initView(sourceObj)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.m_sourceObj = sourceObj
    self:refreshData()
    self.ui.m_titleLabel:setString(getLang("105149"))
    return true
end

function armyUpgradeSelectView_v2025:onEnter()
    dump("armyUpgradeSelectView_v2025:onEnter")
    registerScriptObserver(self, self.refreshSelect, "ArmyUpgrade_select_back")
end

function armyUpgradeSelectView_v2025:onExit()
    dump("armyUpgradeSelectView_v2025:onExit")
    unregisterScriptObserver(self, "ArmyUpgrade_select_back")
end

function armyUpgradeSelectView_v2025:refreshData(  )
    self.ui:setTableViewDataSource("m_listTableView", self.m_sourceObj)
end

function armyUpgradeSelectView_v2025:onTouchBegan(x, y)
    -- if not touchInside(self.ui.m_touchNode, x, y) then
    --     self:call("closeSelf")
    -- end
    return true
    
end

function armyUpgradeSelectView_v2025:onTouchMoved(x, y)
end

function armyUpgradeSelectView_v2025:onTouchEnded(x, y)
end

function armyUpgradeSelectView_v2025:onCloseButtonClick(  )
    self:call("closeSelf")
end

function armyUpgradeSelectView_v2025:refreshSelect()
    self:onCloseButtonClick()
end


return armyUpgradeSelectView_v2025
