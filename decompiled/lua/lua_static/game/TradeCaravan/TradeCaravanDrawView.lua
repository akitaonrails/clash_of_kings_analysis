local superClass = Drequire("game.magic.LuckDraw.MagicLuckDrawTipView")
local TradeCaravanDrawView = class("TradeCaravanTrainSetView", superClass)

function TradeCaravanDrawView:create(name, key, callback)
    local view = TradeCaravanDrawView.new(name, key, callback)
    Drequire("game.magic.LuckDraw.MagicLuckDrawTipView_ui"):create(view, 1)
    view:initView()
    return view
end

function TradeCaravanDrawView:ctor(name, key, callback)
    superClass.ctor(self, name, callback)
    self.key = key
end

function TradeCaravanDrawView:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.m_mainTitle:setString(self.name)

    self.ui.m_tipTitle:setString(getLang("169809"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("confirm"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, getLang("cancel_btn_label"))
    self.ui.m_selectSp:setVisible(false)
end

function TradeCaravanDrawView:onClickSet()
    local visible = not self.ui.m_selectSp:isVisible()
    self.ui.m_selectSp:setVisible(visible)

    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    if visible then
        local tomorrowTime = GlobalDataCtr.getTomorrowTime()
        CCUserDefault:sharedUserDefault():setIntegerForKey(self.key .. uid, tomorrowTime)
        CCUserDefault:sharedUserDefault():flush()
    else
        CCUserDefault:sharedUserDefault():setIntegerForKey(self.key .. uid, 0)
        CCUserDefault:sharedUserDefault():flush()
    end
end

return TradeCaravanDrawView