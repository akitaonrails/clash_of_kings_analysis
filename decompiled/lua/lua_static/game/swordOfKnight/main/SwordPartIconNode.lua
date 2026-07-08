--[[
Description: 骑士之剑剑身部件Icon
Author: HanXiaoQiang
Date: 2020-08-12 10:40:43
LastEditTime: 2020-09-15 10:14:06
LastEditors: HanXiaoQiang
--]]

local SwordPartIconNode = class("SwordPartIconNode",cc.Node)
local CONST_DATA = Drequire("game.swordOfKnight..models.SwordOfKnightConstData")

--type: 1-主界面上的
function SwordPartIconNode:ctor(type,idx)
    self.m_type = type
    self.m_index = idx == nil and -1 or idx
    utils.getExtendClass( "Template_ui" ):create(self,"SOKSwordPartIconNode.ccbi",0,nil,true,{"onClickSelf","onClickGetMethod"})
    self:initNode()
end

--刷新部件信息
function SwordPartIconNode:setData(info)
    self.m_info = info
end

function SwordPartIconNode:initNode()
    self.canTouchEvent = false   
    self.ui.m_type2Node:setVisible(false)
    if self.m_type == 2 then
        self.ui.m_type2Node:setVisible(true)
        self.ui.m_type2Node:setPositionY(-20)        
    end
    self:showStars()
end

function SwordPartIconNode:refresh( ... )
    -- body
end

--展示星级
function SwordPartIconNode:showStars()
    local down = "ICON_xingxing02.png"
    local up = "ICON_xingxing01.png"
    local node = cc.Node:create()
    self.ui.m_type3Node:removeChildByName("star")
    node:setName("star")
    self.ui.m_type3Node:addChild(node)
    node:setPositionY(-90)

    local scale = 0.3
    local offset = 16
    for i=1,6 do
        local spr = CCLoadSprite:createSprite(down)
        spr:setScale(scale)
        spr:setPositionX((i-3.5)*offset)
        node:addChild(spr)
        if i <= 3 then
            local spr2 = CCLoadSprite:createSprite(up)
            spr2:setScale(scale)
            spr2:setPositionX((i-3.5)*offset)
            node:addChild(spr2)
        end       
    end
end

function SwordPartIconNode:setCanTouch(canTouch)
    self.canTouchEvent = canTouch
end

--点击事件
function SwordPartIconNode:onClickSelf()
    --没有点击直接返回
    if not self.canTouchEvent then
        return
    end
    if self.m_type == 1 then
        --石中剑升级
        local view = Drequire("game.swordOfKnight.SOKSPartInfoView").new(self.m_info)
        if view then
            PopupViewController:addPopupView(view)
        end        
    else        
        --湖中剑升星
        local view = Drequire("game.swordOfKnight.SOKHPartUpgradeView").new(self.m_info)
        if view then
            PopupViewController:addPopupView(view)
        end
    end
end

--点击获取途径
function SwordPartIconNode:onClickGetMethod()
    --TODO
end

return SwordPartIconNode