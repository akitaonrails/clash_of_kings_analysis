local FlowerMainView = class("FlowerMainView", PopupBaseView)

function FlowerMainView:create()
    local view = FlowerMainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "AllServerRank_face")
    Drequire("game.flower.FlowerMainView_ui"):create(view, 1)
    if view:initView() then return view end
end

function FlowerMainView:ctor()
    -- self.mainPage = 2
    self.subPage = 1
end

function FlowerMainView:initView()
    self:onClickLocal()
    return true
end

function FlowerMainView:onClickGlobal()
    self.mainPage = 1

    self.ui.m_globalBtn:setEnabled(false)
    self.ui.m_localBtn:setEnabled(true)

    self:refreshSubPage()
end

function FlowerMainView:onClickLocal()
    self.mainPage = 2

    self.ui.m_globalBtn:setEnabled(true)
    self.ui.m_localBtn:setEnabled(false)

    self:refreshSubPage()
end

function FlowerMainView:refreshSubPage()
    if self.subPage == 1 then
        self:onClickPage1()
    elseif self.subPage == 2 then
        self:onClickPage2()
    else
        self:onClickPage3()
    end
end

function FlowerMainView:onClickPage1()
    self.subPage = 1

    self.ui.m_pageBtn1:setEnabled(false)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(true)

    if self.mainNode then
        self.mainNode:removeFromParent()
    end

    local size = self.ui.m_listNode:getContentSize()
    if self.mainPage == 1 then
        self.mainNode = Drequire("game.flower.MainNode").new(size)
    else
        self.mainNode = Drequire("game.flower.LocalMainNode").new(size)
    end
    self.ui.m_listNode:addChild(self.mainNode)


    if self.mainNode then self.mainNode:setVisible(true) end
    if self.glamourNode then self.glamourNode:setVisible(false) end
    if self.guardNode then self.guardNode:setVisible(false) end
end

function FlowerMainView:onClickPage2()
    self.subPage = 2

    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(false)
    self.ui.m_pageBtn3:setEnabled(true)

    if self.glamourNode then
        self.glamourNode:removeFromParent()
    end

    local size = self.ui.m_listNode:getContentSize()

    if self.mainPage == 1 then
        self.glamourNode = Drequire("game.flower.GlamourNode").new(size)
    else
        self.glamourNode = Drequire("game.flower.LocalGlamourNode").new(size)
    end
    self.ui.m_listNode:addChild(self.glamourNode)

    if self.mainNode then self.mainNode:setVisible(false) end
    if self.glamourNode then self.glamourNode:setVisible(true) end
    if self.guardNode then self.guardNode:setVisible(false) end
end

function FlowerMainView:onClickPage3()
    self.subPage = 3

    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(false)

    if self.guardNode then
        self.guardNode:removeFromParent()
    end
    local size = self.ui.m_listNode:getContentSize()
    if self.mainPage == 1 then
        self.guardNode = Drequire("game.flower.GuardNode").new(size)
    else
        self.guardNode = Drequire("game.flower.LocalGuardNode").new(size)
    end
    self.ui.m_listNode:addChild(self.guardNode)

    if self.mainNode then self.mainNode:setVisible(false) end
    if self.glamourNode then self.glamourNode:setVisible(false) end
    if self.guardNode then self.guardNode:setVisible(true) end
end

return FlowerMainView