-- start cooperation
-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 协作任务确认框-点击+号

local GiantDragonConfirm = class("GiantDragonConfirm", PopupBaseView)

function GiantDragonConfirm:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonConfirm.ccbi",0,nil,true,
    {'onOkClick'})
	self:initView(params)
end

function GiantDragonConfirm:initView(params)
    self:registerTouchFuncs()
    self.m_params = params
    local itemId = params.id
    local currComp = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,itemId)
    local itemNum = currComp:getNum()
    self.ui.m_btnOK:setEnabled(itemNum >= 1)
    self.ui.m_labelTitle:setString(getLang('165108', currComp:getNum()))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOK, getLang('confirm'))
    local name = currComp:getName()
    self.ui.m_labelContent:setString(getLang('52247004'))
    local goods_icon = utils.makeGoodsIcon(itemId,1,nil,{"icon_kuang.png",
    80,1,{cc.c3b(255, 255, 255),20} })
    self.ui.m_itemNode:addChild(goods_icon)
end

function GiantDragonConfirm:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function GiantDragonConfirm:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function GiantDragonConfirm:onTouchMoved(x, y)
end

function GiantDragonConfirm:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function GiantDragonConfirm:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function GiantDragonConfirm:onClickCancel()
    self:onClickClose()
end

function GiantDragonConfirm:onOkClick()
    if self.m_params.callback then
        self.m_params.callback()
    end
    self:onClickClose()
end

return GiantDragonConfirm