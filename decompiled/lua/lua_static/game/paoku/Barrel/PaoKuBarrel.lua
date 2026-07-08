local PaoKuSoundUtil = Drequire("game.paoku.CommonUtil.PaoKuSoundUtil")
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameBarrier = Drequire("game.paoku.PaoKuGameBarrier")
local PaoKuBarrel = class("PaoKuBarrel", PaoKuGameBarrier)

function PaoKuBarrel:create(ctrl, system, config)
    local block = PaoKuBarrel.new(ctrl, system)
    block:init(config)
    return block
end

function PaoKuBarrel:ctor(ctrl, system, config)
    PaoKuBarrel.super.ctor(self, ctrl)
    self.m_system = system
    self.m_hp = 0
end

function PaoKuBarrel:init(config)
    self:resetData()
    self:setConfig(config) 
    self:parseParam(config)
end

-- 缓存 PaoKuBarrelUpdateCom 每帧用到的 3 个 com 引用，省 hash 查找
function PaoKuBarrel:cacheComRefs()
    self.m_moveToEndCom = self:getCom("PaoKuMoveToEndCom")
    self.m_moveScaleCom = self:getCom("PaoKuMoveScaleCom")
    self.m_spriteCom    = self:getCom("PaoKuBarrelSpriteCom")
end

function PaoKuBarrel:resetData()
    PaoKuBarrel.super.resetData(self)
    self.m_hp = 0
end

function PaoKuBarrel:parseParam(param)
    PaoKuBarrel.super.parseParam(self, param)
    self.m_hp = param.value
end

function PaoKuBarrel:onCollisionBullet(bullet)
    local damage = bullet:getConfigType("hurt")
    self.m_hp = self.m_hp - damage
    if self.m_hp <= 0 then
        self:setState(PaoKuCommon.BarrierState.Dead)
        self:showDeadAnimation()
        
        local type = self:getConfigType("barrelType")
        local config = self:getConfig()
        local fun = function()
            self.m_system:brokenBarrel(type, config)
        end
        if type == PaoKuCommon.BarrelType.Weapon then
            self.m_system:flyWeaopn(self, fun)
        else
            fun()
        end
    end
    local numberCom = self:getCom("PaoKuBarrelNumber")
    numberCom:setNumber(self.m_hp)
    --numberCom:setNumVisible(self.m_hp > 0)
end

function PaoKuBarrel:onCollisionSoldier()
    self:setState(PaoKuCommon.BarrierState.Dead)
    self:showDeadAnimation()
end

function PaoKuBarrel:showDeadAnimation()
    local barrelType = self:getCom("PaoKuBarrelType")
    if self:getConfigType("barrelType") == PaoKuCommon.BarrelType.Weapon then
        barrelType:setVisible(false)
    end
    local spriteCom = self:getCom("PaoKuBarrelSpriteCom")
    spriteCom:setDeadAnimation(self.m_system:getAnimationFrames("dead"), self.m_system:getAnimationFrames("baozha"), PaoKuCommon.Speed,
        function ()
            self.m_system:recycleBarrel(self)
    end)
    PaoKuSoundUtil.play(SoundName.paoku_barrel_explosion)
end

function PaoKuBarrel:showMoveAnimation()
    local sprite = self:getCom("PaoKuBarrelSpriteCom")
    if sprite then
        sprite:setAnimation(self.m_system:getAnimationFrames("move"), PaoKuCommon.Speed)
    end
end


return PaoKuBarrel