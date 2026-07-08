local RankView = class("RankView", PopupBaseView)

function RankView:ctor()
    Drequire("game.worldCraft.room.RankView_ui"):create(self, 1)
    self:onClickPage2()
end

function RankView:onClickPage1()
    self.ui.m_pageBtn1:setEnabled(false)
    self.ui.m_pageBtn2:setEnabled(true)

    self:showRank("craft_room", "35366031")
end

function RankView:onClickPage2()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(false)
    
    self:showRank("craft_room", "35366030")
end

function RankView:showRank(rankName, configId)
    local config = 
    {
        name = rankName,
        id = configId,
    }

    local size = self.ui.m_listNode:getContentSize()
    local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
                config.id, config.name, size
            )

    self.ui.m_listNode:removeAllChildren()
    self.ui.m_listNode:addChild(rankView)
end

return RankView