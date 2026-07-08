local FunMatchMainView = class("FunMatchMainView", Drequire("game.worldCraft.match.MatchMainView"))

function FunMatchMainView:funMode()
    self.ui.m_pageBtn2:setVisible(false)
    self.ui.m_pageBtn3:setVisible(false)
    self.ui.m_line1Sp:setVisible(false)
    self.ui.m_line2Sp:setVisible(false)

    self.ui.m_pageBtn1:setPositionX(0)
    self.ui.m_pageBtn1:setPreferredSize(cc.size(618, 67))
    self.ui.m_titleTxt:setString(getLang("671071"))
end

function FunMatchMainView:onClickPage1()
    if not self.teamNode then
        self.teamNode = Drequire("game.worldCraft.fun.FunTeamNode"):create(self.size)
        self.ui.m_listNode:addChild(self.teamNode)
    end

    if self.teamNode then self.teamNode:setVisible(true) end
    if self.guessNode then self.guessNode:setVisible(false) end
    if self.shopNode then self.shopNode:setVisible(false) end

    self.ui.m_pageBtn1:setEnabled(false)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(true)
end

return FunMatchMainView