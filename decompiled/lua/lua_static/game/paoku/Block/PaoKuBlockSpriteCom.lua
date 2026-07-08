local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuBlockSpriteCom = class("PaoKuBlockSpriteCom", PaoKuGameObjCom)
PaoKuBlockSpriteCom.key_name = "PaoKuBlockSpriteCom"

function PaoKuBlockSpriteCom:create(obj, param)
    local com = PaoKuBlockSpriteCom.new()
    com:init(obj, param)
    return com
end

function PaoKuBlockSpriteCom:init(obj, param)
    PaoKuBlockSpriteCom.super.init(self, obj, param)

    local sprite = obj:getCom("PaoKuSprite")
    if not sprite then
        sprite = Drequire("game.paoku.CommonCom.PaoKuSprite"):create(obj, param)
    else
        sprite:init(obj, param)
    end
    sprite:setAnchorPoint(self.m_obj:getSpAnchorPoint())

    local numberCom = obj:getCom("PaoKuBlockNumber")
    if not numberCom then
        numberCom = Drequire("game.paoku.Block.PaoKuBlockNumber"):create(obj, param)
    else
        numberCom:init(obj, param)
    end

    self:setScale(obj:getScale())
end

function PaoKuBlockSpriteCom:setScale(num)
    local sprite = self.m_obj:getCom("PaoKuSprite")
    sprite:setScale(num)
    local numberCom = self.m_obj:getCom("PaoKuBlockNumber")
    numberCom:setScale(num)
end

function PaoKuBlockSpriteCom:setPosition(pos)
    local sprite = self.m_obj:getCom("PaoKuSprite")
    sprite:setPosition(pos)
    local numberCom = self.m_obj:getCom("PaoKuBlockNumber")
    numberCom:setPosition(pos)
end

function PaoKuBlockSpriteCom:setZOrder(zOrder)
    local sprite = self.m_obj:getCom("PaoKuSprite")
    sprite:setZOrder(zOrder)
    local numberCom = self.m_obj:getCom("PaoKuBlockNumber")
    numberCom:setZOrder(zOrder)
end

function PaoKuBlockSpriteCom:update()
    local pos = self.m_obj:getPosition()
    self:setPosition(pos)
    local winSize = cc.Director:getInstance():getWinSize()
    local height = (winSize.height - pos.y + 1) * winSize.width
    self:setZOrder(height)
    self:setScale(self.m_obj:getScale())
end

return PaoKuBlockSpriteCom