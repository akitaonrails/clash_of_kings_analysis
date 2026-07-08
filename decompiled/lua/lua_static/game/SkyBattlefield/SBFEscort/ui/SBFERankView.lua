local SBFERankView = class("SBFERankView", PopupBaseView)

function SBFERankView:create()
    local view = SBFERankView.new()
    Drequire("game.SkyBattlefield.SBFEscort.ui.SBFERankView_ui"):create(view, 1)
    if view:initView() then return view end
end

function SBFERankView:initView()
    self:onClickPage1()
    return true
end

function SBFERankView:onEnter()
    
end

function SBFERankView:onExit()

end

function SBFERankView:onClickPage1()
    self.ui.m_pageBtn1:setEnabled(false)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(true)

    if not self.mainNode then
        local size = self.ui.m_listNode:getContentSize()
        self.mainNode = Drequire("game.commercialDarts.rank.MainNode"):create(size)
        self.ui.m_listNode:addChild(self.mainNode)
    end

    if self.mainNode then self.mainNode:setVisible(true) end
    if self.allServerNode then self.allServerNode:setVisible(false) end
    if self.mineServerNode then self.mineServerNode:setVisible(false) end
end

function SBFERankView:onClickPage2()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(false)
    self.ui.m_pageBtn3:setEnabled(true)

    if self.allServerNode then
        self.allServerNode:removeFromParent()
    end

    local size = self.ui.m_listNode:getContentSize()
    self.allServerNode = Drequire("game.commercialDarts.rank.AllServerNode"):create(size)
    self.ui.m_listNode:addChild(self.allServerNode)

    if self.mainNode then self.mainNode:setVisible(false) end
    if self.allServerNode then self.allServerNode:setVisible(true) end
    if self.mineServerNode then self.mineServerNode:setVisible(false) end
end

function SBFERankView:onClickPage3()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(false)

    if self.mineServerNode then
        self.mineServerNode:removeFromParent()
    end
    local size = self.ui.m_listNode:getContentSize()
    self.mineServerNode = Drequire("game.commercialDarts.rank.MineServerNode"):create(size)
    self.ui.m_listNode:addChild(self.mineServerNode)

    if self.mainNode then self.mainNode:setVisible(false) end
    if self.allServerNode then self.allServerNode:setVisible(false) end
    if self.mineServerNode then self.mineServerNode:setVisible(true) end
end

function SBFERankView:onClickTip()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("41576297"))
    PopupViewController:addPopupView(view)
end

return SBFERankView