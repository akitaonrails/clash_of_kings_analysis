local config = {
    scale = 0.5
}

local PaoKuNumber = class("PaoKuNumber")

function PaoKuNumber:ctor(system)
    self.m_system = system
end

function PaoKuNumber:create(system, value, parentNode, isCrit)
    local node = PaoKuNumber.new(system)
    node:init(value, parentNode, isCrit)
    return node
end

function PaoKuNumber:init(value, parentNode, isCrit)
    if not self.m_node then
        self.m_node = cc.Node:create()
        parentNode:addChild(self.m_node)
        self.m_sprites = {}
    end

    self.m_node:setScale(1)
    self.m_node:stopAllActions()
    self.m_node:setVisible(false)

    if not self.m_critSp then
        local scale = 0.8
        self.m_critSp = CCLoadSprite:createSprite("xiaoyouxi_baoji.png")
        self.m_node:addChild(self.m_critSp)
        self.m_critSp:setVisible(false)
        self.m_critSp:setScale(scale)
        table.insert(self.m_sprites, self.m_critSp)
        self.m_firstWidth = self.m_critSp:getContentSize().width * scale - 50
    end
    self.m_isCrit = isCrit
    if isCrit then
        self.m_critSp:setVisible(true)
    else
        self.m_critSp:setVisible(false)
    end

    self:setNumber(value, isCrit)
end

function PaoKuNumber:setNumber(num, isCrit)
    local str = tostring(num)
    if #str > #self.m_sprites - 1 then
        for i=1,#str-(#self.m_sprites-1),1 do
            self:addSprite()
        end
    end
    for i=2,#self.m_sprites do
        self.m_sprites[i]:setVisible(false)
    end
    local width = 0
    local height = 0
    local index = 2
    if isCrit then
        index = 1
    end
    local count = 1
    for i = index, #str + 1 do
        if i > 1 then
            local char = str:sub(count, count)
            local sprite = self.m_sprites[i]
            sprite:setVisible(true)
            sprite:setSpriteFrame("Black_" .. char .. ".png")
            width = width + sprite:getContentSize().width * config.scale
            height = sprite:getContentSize().height * config.scale
            sprite:setScale(config.scale)
            count = count + 1
        else
            width = width + self.m_firstWidth
        end
    end
    self.m_size = cc.size(width, height)
    local x = -width / 2
    for i = index, #str + 1 do
        local sprite = self.m_sprites[i]
        if isCrit and i == 1 then
            x = x + self.m_firstWidth / 2
            sprite:setPosition(cc.p(x, 0))
            x = x + self.m_firstWidth / 2
        else
            x = x + sprite:getContentSize().width * sprite:getScale() / 2
            sprite:setPosition(cc.p(x, 0))
            x = x + sprite:getContentSize().width * sprite:getScale() / 2
        end
    end
end

function PaoKuNumber:addSprite()
    local sprite = CCLoadSprite:createSprite("btn_help02.png")
    table.insert(self.m_sprites, sprite)
    self.m_node:addChild(sprite)
    sprite:setScale(config.scale)
end

function PaoKuNumber:setPosition(pos)
    self.m_node:setPosition(pos)
end

function PaoKuNumber:getContentSize()
    return self.m_size
end

function PaoKuNumber:show(pos)
    self.m_node:stopAllActions()
    local delay = cc.DelayTime:create(0.2)
    local delay2 = cc.CallFunc:create(function ()
        self.m_node:setVisible(true)
    end)
    local action = nil
    local action2 = cc.CallFunc:create(function ()
        self.m_node:setVisible(false)
        self.m_system:recycle(self)
    end)
    local sequence = nil
    if self.m_isCrit then
        local scaleAction = cc.ScaleTo:create(0.5, 1.5)
        action = cc.MoveTo:create(0.5, cc.p(pos.x, pos.y + 25))
        action = cc.EaseExponentialOut:create(cc.Spawn:create(action, scaleAction))
        local move2 = cc.MoveTo:create(0.5, cc.p(pos.x, pos.y + 50))
        sequence = cc.Sequence:create(delay, delay2, action, move2, action2)
    else
        action = cc.MoveTo:create(1, cc.p(pos.x, pos.y + 50))
        sequence = cc.Sequence:create(delay, delay2, action, action2)
    end
    self.m_node:runAction(sequence)
end

return PaoKuNumber