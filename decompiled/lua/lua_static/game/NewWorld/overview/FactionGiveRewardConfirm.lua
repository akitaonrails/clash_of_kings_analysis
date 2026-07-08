
-- @Description: 纷争战场 封赏选择二次确认
local FactionGiveRewardConfirm = class('FactionGiveRewardConfirm', PopupBaseView)
function FactionGiveRewardConfirm:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionGiveRewardConfirm.ccbi",0,viewSize,true
    ,{'onClickBtnOK'})
    self.m_callback = params.callback
    self:initView(params)
end

function FactionGiveRewardConfirm:initView(params)
    self:registerTouchFuncs()
    local userData = params.userData
    local boxItemid = params.boxItemid
    local goodsName = utils.getItemNameByItemId( boxItemid )
    self.ui.m_msglabel:setString(getLang('52248117', "#"..userData.sid, userData.name, goodsName))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOK, getLang('52248118'))
end

function FactionGiveRewardConfirm:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function FactionGiveRewardConfirm:onClickBtnOK()
    self:closeSelf()
    if self.m_callback then
        self.m_callback()
    end
end

function FactionGiveRewardConfirm:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function FactionGiveRewardConfirm:onTouchMoved(x, y)
    self.touchedInView = false
end

function FactionGiveRewardConfirm:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_nodeBg, x, y) then 
        self:closeSelf()
    end
end

function FactionGiveRewardConfirm:onCleanup()
end

return FactionGiveRewardConfirm