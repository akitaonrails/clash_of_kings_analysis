---------------------------------------------------------------------------------------------
-- 模块 : COK - 装扮
-- 描述 : 附魔 展示返回道具数量视图
---------------------------------------------------------------------------------------------
local FuMoNewRebornItemView = class("FuMoNewRebornItemView", PopupBaseView)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function FuMoNewRebornItemView:ctor(returnNum)
	CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_face")
    utils.getExtendClass( "Template_ui" ):create(self,"FuMoNewRebornItemView.ccbi",0,nil,true,{
        'onClickConfirm', 'onCloseButtonClick'
    })
	self:initView(returnNum)
    self:registerTouchFuncs()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function FuMoNewRebornItemView:initView(returnNum)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang('confirm'))
    self.ui.m_labelDes:setString(getLang('52655001'))
    self.ui.m_titleTxt:setString(getLang('102271'))
    self.ui.m_labelNum:setString('x ' .. returnNum)
    local itemId = FuMoNewMgr.getInstance():getFuMoNewQuery():getCostItem()
    local goods_icon = utils.makeGoodsIcon(itemId,nil,nil,{"icon_kuang.png",
    70,1,{cc.c3b(255, 255, 255),20} })
    goods_icon.m_nameTxt:setVisible(false)
    self.ui.m_itemNode:addChild(goods_icon)
    self.ui.m_itemNode:setPositionX(-50 - self.ui.m_labelNum:getContentSize().width / 2)
    return true
end
---------------------------------------------------------------------------------------------
-- onClickConfirm -- 点击确认按钮
---------------------------------------------------------------------------------------------
function FuMoNewRebornItemView:onClickConfirm()
    self:closeSelf()
end
---------------------------------------------------------------------------------------------
-- onCloseButtonClick -- 点击关闭按钮
---------------------------------------------------------------------------------------------
function FuMoNewRebornItemView:onCloseButtonClick()
    self:closeSelf()
end
---------------------------------------------------------------------------------------------
-- onTouchBegan -- 触摸开始
---------------------------------------------------------------------------------------------
function FuMoNewRebornItemView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end
    return true
end
---------------------------------------------------------------------------------------------
-- onTouchMoved -- 触摸移动
---------------------------------------------------------------------------------------------
function FuMoNewRebornItemView:onTouchMoved(x, y)
end
---------------------------------------------------------------------------------------------
-- onTouchEnded -- 触摸结束
---------------------------------------------------------------------------------------------
function FuMoNewRebornItemView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end
return FuMoNewRebornItemView
