local SBFEEnemyTipView = class("SBFEEnemyTipView", PopupBaseView)

function SBFEEnemyTipView:ctor(data)
    self.name = data.escortName
    self.uuid = data.uuid

    self.ctrl = SBFEController.getInstance()
    Drequire("game.SkyBattlefield.SBFEscort.ui.SBFEEnemyTipView_ui"):create(self, 1)
    self:initView()
end

function SBFEEnemyTipView:initView()
    registerTouchHandler(self)
    self.ui.m_contentText:setString(getLang("5504316", self.name))
end

function SBFEEnemyTipView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function SBFEEnemyTipView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

function SBFEEnemyTipView:onClickSet()
    local isVisible = self.ui.m_selectSp:isVisible()
    local nowVisible = not visible
    self.ui.m_selectSp:setVisible(nowVisible)

    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    if nowVisible then
        local tomorrowTime = GlobalDataCtr.getTomorrowTime()
        CCUserDefault:sharedUserDefault():setIntegerForKey("CommercialEnemyTip" .. uid, tomorrowTime)
        CCUserDefault:sharedUserDefault():flush()
    else
        CCUserDefault:sharedUserDefault():setIntegerForKey("CommercialEnemyTip" .. uid, 0)
        CCUserDefault:sharedUserDefault():flush()
    end
end

function SBFEEnemyTipView:onClickBtn()
    self.ctrl:jumpCamel(self.uuid)
end

return SBFEEnemyTipView