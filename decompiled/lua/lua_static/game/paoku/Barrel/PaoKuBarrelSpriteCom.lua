local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuBarrelSpriteCom = class("PaoKuBarrelSpriteCom", PaoKuGameObjCom)
PaoKuBarrelSpriteCom.key_name = "PaoKuBarrelSpriteCom"

local requireArray = {"game.paoku.CommonCom.PaoKuSprite", "game.paoku.Barrel.PaoKuBarrelExplodeSprite", "game.paoku.Barrel.PaoKuBarrelNumber", "game.paoku.Barrel.PaoKuBarrelType"}
local comArray = {"PaoKuSprite", "PaoKuBarrelExplodeSprite", "PaoKuBarrelNumber", "PaoKuBarrelType"}

function PaoKuBarrelSpriteCom:create(obj, param)
    local com = PaoKuBarrelSpriteCom.new()
    com:init(obj, param)
    return com
end

function PaoKuBarrelSpriteCom:init(obj, param)
    PaoKuBarrelSpriteCom.super.init(self, obj, param)

    for _, comName in ipairs(comArray) do
        local com = obj:getCom(comName)
        if not com then
            com = Drequire(requireArray[_]):create(obj, param)
        else
            com:init(obj, param)
        end
    end

    for _, comName in ipairs(comArray) do
        local com = obj:getCom(comName)
        com:setAnchorPoint(self.m_obj:getSpAnchorPoint())
    end

    local com = obj:getCom("PaoKuBarrelExplodeSprite")
    com:setVisible(false)

    self:setScale(obj:getScale())
    self:setPosition(obj:getPosition()) 
end

function PaoKuBarrelSpriteCom:setScale(num)
    for _, comName in ipairs(comArray) do
        local com = self.m_obj:getCom(comName)
        com:setScale(num)
    end
end

function PaoKuBarrelSpriteCom:setPosition(pos)
    for _, comName in ipairs(comArray) do
        local com = self.m_obj:getCom(comName)
        com:setPosition(pos)
    end
end

function PaoKuBarrelSpriteCom:setZOrder(zOrder)
    for _, comName in ipairs(comArray) do
        local com = self.m_obj:getCom(comName)
        com:setZOrder(zOrder)
    end
end

function PaoKuBarrelSpriteCom:update()
    local pos = self.m_obj:getPosition()
    self:setPosition(pos)
    local winSize = cc.Director:getInstance():getWinSize()
    local height = (winSize.height - pos.y + 1) * winSize.width
    self:setZOrder(height)
    self:setScale(self.m_obj:getScale())
end

function PaoKuBarrelSpriteCom:setAnimationWithCallback(arrayFrame, speed, callback)
    local numberCom = self.m_obj:getCom("PaoKuBarrelNumber")
    numberCom:setVisible(false)

    local sprite = self.m_obj:getCom("PaoKuSprite")
    sprite:setScale(sprite:getScale())
    sprite:setAnimationWithCallback(arrayFrame, speed, callback)
end

function PaoKuBarrelSpriteCom:setAnimation(arrayFrame, speed)
    local sprite = self.m_obj:getCom("PaoKuSprite")
    sprite:setAnimation(arrayFrame, speed)
end

function PaoKuBarrelSpriteCom:setDeadAnimation(arrayFrame1, arrayFrame2, speed, callBack)
    self:setAnimationWithCallback(arrayFrame1, speed, callBack)
    local sprite2 = self.m_obj:getCom("PaoKuBarrelExplodeSprite")
    sprite2:setVisible(true)
    sprite2:setAnimation(arrayFrame2, speed)
end

return PaoKuBarrelSpriteCom