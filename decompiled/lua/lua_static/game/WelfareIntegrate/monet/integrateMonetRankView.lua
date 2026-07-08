local integrateMonetRankView = class("integrateMonetRankView", PopupBaseView)

function integrateMonetRankView:ctor(name)
    Drequire("game.worldCraft.room.RankView_ui"):create(self, 1)
    self.ui.m_titleTxt:setString(name)
    self:onClickPage1()
end

function integrateMonetRankView:onClickPage1()
    self.ui.m_pageBtn1:setEnabled(false)
    self.ui.m_pageBtn2:setEnabled(true)

    self:showRank("MonetRank", "54098823")
end

function integrateMonetRankView:onClickPage2()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(false)
    
    self:showRank("MonetRank", "54098822")
end

function integrateMonetRankView:showRank(rankName, configId)
    local config = {
        name = rankName,
        id = configId,
        viewSize = self.ui.m_listNode:getContentSize(),
    }
    local rankView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView"):create(config)
    self.ui.m_listNode:removeAllChildren()
    self.ui.m_listNode:addChild(rankView)
end

return integrateMonetRankView
