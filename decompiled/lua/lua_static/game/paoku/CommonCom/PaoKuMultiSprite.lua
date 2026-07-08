local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuMultiSprite = class("PaoKuMultiSprite", PaoKuGameObjCom)
PaoKuMultiSprite.key_name = "PaoKuMultiSprite"

function PaoKuMultiSprite:create(obj, param)
    local com = PaoKuMultiSprite.new()
    com:init(obj, param)
    return com
end

function PaoKuMultiSprite:init(obj, param)
    PaoKuMultiSprite.super.init(self, obj, param)
    if not self.m_node then
        self.m_node = cc.Node:create()
        self.m_param.parentNode:addChild(self.m_node)
    end
    self.m_node:setVisible(true)
    self:initMultiSprite(param)
end

function PaoKuMultiSprite:initMultiSprite(param)
    
end

function PaoKuMultiSprite:recycle()
    PaoKuMultiSprite.super.recycle(self)
    self.m_node:setVisible(false)
end

function PaoKuMultiSprite:setZOrder(zOrder)
    self.m_node:setZOrder(zOrder)
end

function PaoKuMultiSprite:setPosition(pos)
    self.m_node:setPosition(pos)
end

function PaoKuMultiSprite:getPosition()
    return self.m_node:getPosition()
end

function PaoKuMultiSprite:setScale(num)
    self.m_node:setScale(num)
end

function PaoKuMultiSprite:setAnchorPoint(anchorPoint)
    self.m_node:setAnchorPoint(anchorPoint)
end

function PaoKuMultiSprite:setVisible(visible)
    self.m_node:setVisible(visible)
end

return PaoKuMultiSprite