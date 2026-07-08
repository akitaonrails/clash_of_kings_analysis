local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuSoldierFireSpriteCom = class("PaoKuSoldierFireSpriteCom", PaoKuGameObjCom)
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
PaoKuSoldierFireSpriteCom.key_name = "PaoKuSoldierFireSpriteCom"

function PaoKuSoldierFireSpriteCom:create(obj, param)
    local com = PaoKuSoldierFireSpriteCom.new()
    com:init(obj, param)
    return com
end

function PaoKuSoldierFireSpriteCom:init(obj, param)
    PaoKuSoldierFireSpriteCom.super.init(self, obj, param)

    local sprite = obj:getCom("PaoKuSoldierFireSprite")
    if not sprite then
        sprite = Drequire("game.paoku.Player.PaoKuSoldierFireSprite"):create(obj, param)
    else
        sprite:init(obj, param)
    end
    sprite:setScale(obj:getScale())

    local sprite2 = obj:getCom("PaoKuSoldierFireDownSprite")
    if not sprite2 then
        sprite2 = Drequire("game.paoku.Player.PaoKuSoldierFireDownSprite"):create(obj, param)
    else
        sprite2:init(obj, param)
    end
    sprite2:setScale(obj:getScale())

    self:setPosition(param.startPos)

    self.m_offset = cc.p(0, 0)
end

function PaoKuSoldierFireSpriteCom:setPosition(pos)
    local sprite = self.m_obj:getCom("PaoKuSoldierFireSprite")
    sprite:setPosition(pos)
    sprite = self.m_obj:getCom("PaoKuSoldierFireDownSprite")
    sprite:setPosition(pos)
end

function PaoKuSoldierFireSpriteCom:setFireData(index, offset, anchorPoint)
    local sprite = self.m_obj:getCom("PaoKuSoldierFireSprite")
    sprite:setAnchorPoint(anchorPoint)
    sprite:setVisible(true)

    sprite = self.m_obj:getCom("PaoKuSoldierFireDownSprite")
    sprite:setAnchorPoint(anchorPoint)
    sprite:setVisible(true)
    
    self.m_offset = offset
    local bullet_offset = cc.pMul(offset, self.m_obj:getScale())
    local offset = cc.pAdd(self.m_obj:getPosition(), bullet_offset)
    self:setPosition(offset)
end

function PaoKuSoldierFireSpriteCom:showFire(index, offset, anchorPoint)
    self:setFireData(index, offset, anchorPoint)
    local sprite = self.m_obj:getCom("PaoKuSoldierFireSprite")
    sprite:setAnimationWithCallback(self.m_obj:getFireAnimationFrames(index, "attack"), PaoKuCommon.Speed, function ()
        sprite:setVisible(false)
    end)

    sprite = self.m_obj:getCom("PaoKuSoldierFireDownSprite")
    sprite:setVisible(false)
    local frames = self.m_obj:getFireAnimationFrames(index, "attackDown")
    if #frames > 0 then
        sprite:setAnimationWithCallback(frames, PaoKuCommon.Speed, function ()
            sprite:setVisible(false)
        end)
    end
end

function PaoKuSoldierFireSpriteCom:showFireRepeat(index, offset, anchorPoint)
    self:setFireData(index, offset, anchorPoint)
    local sprite = self.m_obj:getCom("PaoKuSoldierFireSprite")
    local action = sprite:getActionByTag(1000)
    if not action then
        sprite:setAnimation(self.m_obj:getFireAnimationFrames(index, "attack"), PaoKuCommon.Speed)
    end

    local sprite2 = self.m_obj:getCom("PaoKuSoldierFireDownSprite")
    local action2 = sprite2:getActionByTag(1000)
    local frames = self.m_obj:getFireAnimationFrames(index, "attackDown")
    if not action2 then
        if #frames > 0 then
            sprite2:setAnimation(frames, PaoKuCommon.Speed)
        end
    end
end

function PaoKuSoldierFireSpriteCom:setSpritePosition(pos)
    pos = pos or self.m_obj:getPosition()
    local bullet_offset = cc.pMul(self.m_offset, self.m_obj:getScale())
    local offset = cc.pAdd(pos, bullet_offset)
    self:setPosition(offset)
end

return PaoKuSoldierFireSpriteCom