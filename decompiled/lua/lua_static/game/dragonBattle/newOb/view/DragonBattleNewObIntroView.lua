local DragonBattleNewObIntroView = class("DragonBattleNewObIntroView", PopupBaseView)

function DragonBattleNewObIntroView:create()
    local view = DragonBattleNewObIntroView.new()
    Drequire("game.dragonBattle.DragonBattleOBIntroView_ui"):create(view, 0)
    if view:initView() then return view end
end

function DragonBattleNewObIntroView:initView()
    self:setHDPanelFlag(true)
    if CCCommonUtilsForLua:isIosAndroidPad() then self.ui.nodeccb:setScale(2.0) end

    registerTouchHandler(self)

    self.ui.m_intro1Txt:setString(getLang("9711002"))
    self.ui.m_intro2Txt:setString(getLang("9711003"))
    self.ui.m_intro3Txt:setString(getLang("9711004"))
    self.ui.m_intro4Txt:setString(getLang("9711005"))

    return true
end

function DragonBattleNewObIntroView:onEnter()

end

function DragonBattleNewObIntroView:onExit()

end

function DragonBattleNewObIntroView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_bg, x, y) then 
        self.touchPoint = ccp(x, y)
        return true
    end
end

function DragonBattleNewObIntroView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) then
        self:call("closeSelf")
    end
end

return DragonBattleNewObIntroView