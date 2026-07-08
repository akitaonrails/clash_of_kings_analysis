local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")

local PaoKuBulletSpriteCom = class("PaoKuBulletSpriteCom", PaoKuGameObjCom)
PaoKuBulletSpriteCom.key_name = "PaoKuBulletSpriteCom"

function PaoKuBulletSpriteCom:create(obj, param)
    local com = PaoKuBulletSpriteCom.new()
    com:init(obj, param)
    return com
end

function PaoKuBulletSpriteCom:init(obj, param)
    PaoKuBulletSpriteCom.super.init(self, obj, param)

    local sprite = obj:getCom("PaoKuSprite")
    if not sprite then
        sprite = Drequire("game.paoku.CommonCom.PaoKuSprite"):create(obj, param)
    else
        sprite:init(obj, param)
    end

    sprite:setAnchorPoint(obj:getSpAnchorPoint())
    sprite:setPosition(obj:getPosition())
    sprite:setScale(obj:getScale())
    sprite:setRotation(obj:getRotation())
end

function PaoKuBulletSpriteCom:update()
    local pos = self.m_obj:getPosition()
    local sprite = self.m_obj:getCom("PaoKuSprite")
    sprite:setPosition(pos)
    sprite:setRotation(self.m_obj:getRotation())
    sprite:setScale(self.m_obj:getScale())
end

return PaoKuBulletSpriteCom