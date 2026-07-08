-- @Description: 纷争战场 说明页面
local FactionKingdomTipView = class('FactionKingdomTipView', PopupBaseView)
function FactionKingdomTipView:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomTipView.ccbi",0,viewSize,true
    ,{'onClickCloseBtn'})
    self:initView(params)
end

function FactionKingdomTipView:initView(params)
    self:registerTouchFuncs()
    self.ui.m_titleName:setString(params.title)
    local t_lb = utils.getExtendClass("adaptLabelTTF").create(params.info,
        cc.size(530,550),{cc.c3b(236,220,170),18})
    local tt = self.ui.m_msglabel
    local tx,ty = tt:getPosition()
    local pa = tt:getParent()
    pa:addChild(t_lb)
    t_lb:setPosition(cc.p(tx + 530 /2,ty))
end

function FactionKingdomTipView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function FactionKingdomTipView:onClickCloseBtn()
    self:closeSelf()
end

function FactionKingdomTipView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function FactionKingdomTipView:onTouchMoved(x, y)
    self.touchedInView = false
end

function FactionKingdomTipView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_nodeBg, x, y) then 
        self:closeSelf()
    end
end

function FactionKingdomTipView:onCleanup()
end

return FactionKingdomTipView