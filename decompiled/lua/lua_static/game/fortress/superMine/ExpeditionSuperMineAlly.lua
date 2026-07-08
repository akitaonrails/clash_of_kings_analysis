local ExpeditionSuperMineAlly = class("ExpeditionSuperMineAlly", Drequire("game.fortress.superMine.ExpeditionSuperMineView"))

function ExpeditionSuperMineAlly:create(cityIndex, tileData)
    local view = ExpeditionSuperMineAlly.new(cityIndex, tileData)
    if view:initView() then return view end
end

function ExpeditionSuperMineAlly:initView()
    self.ui.m_selfNode:setVisible(false)
    self.ui.m_allyNode:setVisible(true)
    self.ui.m_foeNode:setVisible(false)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_recallAllyBtn, getLang("600086"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_closeAllyBtn, getLang("600082"))

    if self.parentOccupy and self.luaType == WorldCityType.expedition_super_mine_sub  then
        self.ui.m_recallAllyBtn:setVisible(true)
    else
        self.ui.m_recallAllyBtn:setVisible(false)
        self.ui.m_closeAllyBtn:setPositionX(0)
    end
    
    return true
end

function ExpeditionSuperMineAlly:onClickRecallAlly()
    FortressController.getInstance():retreatAlly(self.cityIndex)
    self:call("closeSelf")
end

function ExpeditionSuperMineAlly:onClickCloseAlly()
    self:call("closeSelf")
end

return ExpeditionSuperMineAlly