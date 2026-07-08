-- @Author:fenghaibin 
-- @Date: 2021-03-25
-- @Description: 点石成金 回收node

local GoldenTouchRecycleNode = class("GoldenTouchRecycleNode", function()
    return cc.Layer:create() 
end)

function GoldenTouchRecycleNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"GoldenTouchRecycleNode.ccbi",0,nil,true,nil)
end

function GoldenTouchRecycleNode:refresh(param)
    local itemId = param.id
    local num = param.num
    local goods_icon = utils.makeGoodsIcon(itemId,num,nil,{"icon_kuang.png",
    110,1,{cc.c3b(255, 255, 255),20} })
    goods_icon.m_nameTxt:setVisible(false)
    goods_icon.m_icong_bg:setVisible(false)
    goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.ui.m_iconRoot:removeAllChildren()
    self.ui.m_iconRoot:addChild(goods_icon)
    self.ui.m_pItemLabel:setString(num)
end

return GoldenTouchRecycleNode