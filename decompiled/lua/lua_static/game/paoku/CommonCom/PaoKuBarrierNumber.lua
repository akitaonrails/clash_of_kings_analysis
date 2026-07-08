local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuBarrierNumber = class("PaoKuBarrierNumber", PaoKuGameObjCom)
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
PaoKuBarrierNumber.key_name = "PaoKuBarrierNumber"

function PaoKuBarrierNumber:create(obj, param)
    local com = PaoKuBarrierNumber.new()
    com:init(obj, param)
    return com
end

function PaoKuBarrierNumber:init(obj, param)
    PaoKuBarrierNumber.super.init(self, obj, param)
    self:setNumber(param.value)
end

function PaoKuBarrierNumber:recycle()
    PaoKuBarrierNumber.super.recycle(self)
    self.m_node:setVisible(false)
end

function PaoKuBarrierNumber:setZOrder(zOrder)
    self.m_node:setZOrder(zOrder)
end

function PaoKuBarrierNumber:setPosition(pos)
    local newPos = cc.pAdd(pos, cc.pMul(self.m_obj:getConfigType("numberOffset"), self.m_obj:getScale()))
    self.m_node:setPosition(newPos)
end

function PaoKuBarrierNumber:setScale(num)
    self.m_node:setScale(num)
end

function PaoKuBarrierNumber:setNumber(num)
    local param = self.m_param
    if not self.m_sprites then
        self.m_sprites = {}
        self.m_node = cc.Node:create()
        self.m_param.parentNode:addChild(self.m_node)
    end
    self.m_node:setVisible(true)

    local str = tostring(num)
    if self.m_obj:getConfigType("needSymbol") == 1 and num > 0 then
        str = "+" .. str
    end
    if #str > #self.m_sprites then
        for i=1,#str-#self.m_sprites do
            self:addSprite(param)
        end
    end
    for index, value in ipairs(self.m_sprites) do
        value:setVisible(false)
    end
    local width = 0
    local height = 0
    for i = 1, #str do
        local char = str:sub(i, i)
        local sprite = self.m_sprites[i]
        sprite:setVisible(true)
        sprite:setSpriteFrame(self:getSpriteNumName() .. char .. ".png")
        width = width + sprite:getContentSize().width
        height = sprite:getContentSize().height
    end
    self.m_size = cc.size(width, height)
    local x = -width / 2
    for i = 1, #str do
        local sprite = self.m_sprites[i]
        x = x + sprite:getContentSize().width / 2
        sprite:setPosition(cc.p(x, 0))
        x = x + sprite:getContentSize().width / 2
    end
end

function PaoKuBarrierNumber:addSprite(param)
    local sprite = CCLoadSprite:createSprite("btn_help02.png")
    table.insert(self.m_sprites, sprite)
    self.m_node:addChild(sprite)
end

function PaoKuBarrierNumber:setVisible(visible)
    self.m_node:setVisible(visible)
end

function PaoKuBarrierNumber:setAnchorPoint(anchorPoint)
    self.m_node:setAnchorPoint(anchorPoint)
end

function PaoKuBarrierNumber:getSpriteNumName()
    return self.m_param.spriteNumName
end

return PaoKuBarrierNumber