local DragonBattleOBIntroView = class("DragonBattleOBIntroView", PopupBaseView)

function DragonBattleOBIntroView:create()
    local view = DragonBattleOBIntroView.new()
    Drequire("game.dragonBattle.DragonBattleOBIntroView_ui"):create(view, 0)
    if view:initView() then return view end
end

function DragonBattleOBIntroView:initView()
    self:setHDPanelFlag(true)
    if CCCommonUtilsForLua:isIosAndroidPad() then self.ui.nodeccb:setScale(2.0) end

    registerTouchHandler(self)

    self.ui.m_intro1Txt:setString(getLang("9711002"))
    self.ui.m_intro2Txt:setString(getLang("9711003"))
    self.ui.m_intro3Txt:setString(getLang("9711004"))
    self.ui.m_intro4Txt:setString(getLang("9711005"))

    if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then 
        self.ui.m_intro4Node:setPosition(self.ui.m_intro3Node:getPosition())
        self.ui.m_intro3Node:setVisible(false)
    end
    return true
end

function DragonBattleOBIntroView:onEnter()

end

function DragonBattleOBIntroView:onExit()

end

function DragonBattleOBIntroView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_bg, x, y) then 
        self.touchPoint = ccp(x, y)
        return true
    end
end

function DragonBattleOBIntroView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) then
        self:call("closeSelf")
    end
end

return DragonBattleOBIntroView