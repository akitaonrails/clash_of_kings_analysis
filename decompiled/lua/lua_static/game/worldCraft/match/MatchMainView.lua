local MatchMainView = class("MatchMainView", PopupBaseView)

function MatchMainView:create()
    return MatchMainView.new()
end

function MatchMainView:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()

    Drequire("game.worldCraft.match.MatchMainView_ui"):create(self, 1)
    self:initView()
end

function MatchMainView:initView()
    self.size = self.ui.m_listNode:getContentSize()
    self:onClickPage1()
    self:funMode()

    return true
end

function MatchMainView:funMode()

end

function MatchMainView:onEnter()
    
end

function MatchMainView:onExit()

end

function MatchMainView:onClickPage1()
    if not self.teamNode then
        local fail = self.ctrl:getDataByKey("fail")
        local hasTeam = self.ctrl:checkHasTeam()
        local function jumpGuess() self:onClickPage2() end

        if fail or not hasTeam then
            self.teamNode = Drequire("game.worldCraft.match.FailNode"):create(self.size, jumpGuess)
        else
            if self.ctrl:isLocalMatchNow() then
                self.teamNode = Drequire("game.worldCraft.match.LocalNode"):create(self.size)
            elseif self.ctrl:isGroupMatchNow() then
                self.teamNode = Drequire("game.worldCraft.match.GroupNode"):create(self.size)
            elseif self.ctrl:isKnockMatchNow() then
                self.teamNode = Drequire("game.worldCraft.match.KnockNode"):create(self.size)
            end
        end

        if self.teamNode then
            self.ui.m_listNode:addChild(self.teamNode)
        end
    end

    self.ui.m_pageBtn1:setEnabled(false)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(true)

    if self.teamNode then self.teamNode:setVisible(true) end
    if self.guessNode then self.guessNode:setVisible(false) end
    if self.shopNode then self.shopNode:setVisible(false) end
end

function MatchMainView:onClickPage2()
    if CCCommonUtilsForLua:isFunOpenByKey("wcb_guess") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return 
    end

    if not self.guessNode then
        self.guessNode = Drequire("game.worldCraft.match.WorldCraftQuizNode"):create(self.size)
        if self.guessNode then
            self.ui.m_listNode:addChild(self.guessNode)
        end
    end

    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(false)
    self.ui.m_pageBtn3:setEnabled(true)

    if self.teamNode then self.teamNode:setVisible(false) end
    if self.guessNode then self.guessNode:setVisible(true) end
    if self.shopNode then self.shopNode:setVisible(false) end
end

function MatchMainView:onClickPage3()
    if CCCommonUtilsForLua:isFunOpenByKey("wcb_mall") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return 
    end

    if not self.shopNode then
        self.shopNode = Drequire("game.worldCraft.match.WorldCraftShopNode"):create(self.size)
        if self.shopNode then
            self.ui.m_listNode:addChild(self.shopNode)
        end
    end

    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(false)

    if self.teamNode then self.teamNode:setVisible(false) end
    if self.guessNode then self.guessNode:setVisible(false) end
    if self.shopNode then self.shopNode:setVisible(true) end
end

function MatchMainView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45314")
end

return MatchMainView