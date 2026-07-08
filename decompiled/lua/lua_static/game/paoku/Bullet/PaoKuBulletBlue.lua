local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuBullet = Drequire("game.paoku.Bullet.PaoKuBullet")
local PaoKuBulletBlue = class("PaoKuBulletBlue", PaoKuBullet)

function PaoKuBulletBlue:create(ctrl, system, config)
    local bullet = PaoKuBulletBlue.new(ctrl, system)
    bullet:init(config)
    return bullet
end

function PaoKuBulletBlue:init(config)
    self:resetData()
    self:setConfig(config)
    self:parseParam(config)
end

function PaoKuBullet:onCollision()
    self:setState(PaoKuCommon.BulletState.Dead)
    self:showRemoveAnimation()
end

function PaoKuBullet:showRemoveAnimation()
    local spriteCom = self:getCom("PaoKuSprite")
    local frame = self.m_system:getAnimationFrames(self.m_config.effect, "explore")
    spriteCom:setAnchorPoint(PaoKuCommon.BulletEffectConfig[self.m_config.effect].explodeAnchorPoint)
    spriteCom:setAnimationWithCallback(frame, PaoKuCommon.Speed, function ()
        self.m_system:recycleBullet(self)
    end)
end

return PaoKuBulletBlue