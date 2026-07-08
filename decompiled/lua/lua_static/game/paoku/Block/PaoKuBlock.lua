local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameBarrier = Drequire("game.paoku.PaoKuGameBarrier")
local PaoKuBlock = class("PaoKuBlock", PaoKuGameBarrier)

-- 一发子弹被攻击后，数字 → 下一档 的最小间隔（秒）。
-- 设为 0 → 每帧最多 drain 1（最快但仍是逐帧逐档变化，不会同帧多档跳）。
-- 设为 >0 → 每 tick 一档（数字动画更明显，便于玩家看清）。
local DAMAGE_TICK_INTERVAL = 0.02

function PaoKuBlock:create(ctrl, system, config)
    local block = PaoKuBlock.new(ctrl, system)
    block:init(config)
    return block
end

function PaoKuBlock:ctor(ctrl, system, config)
    PaoKuBlock.super.ctor(self, ctrl)
    self.m_system = system
    self.m_hp = 0
end

function PaoKuBlock:init(config)
    self:resetData()
    self:setConfig(config) 
    self:parseParam(config)
end

-- 缓存 PaoKuBlockUpdateCom 每帧用到的 3 个 com 引用，省 hash 查找
function PaoKuBlock:cacheComRefs()
    self.m_moveToEndCom  = self:getCom("PaoKuMoveToEndCom")
    self.m_moveScaleCom  = self:getCom("PaoKuMoveScaleCom")
    self.m_spriteCom     = self:getCom("PaoKuBlockSpriteCom")
end

function PaoKuBlock:resetData()
    PaoKuBlock.super.resetData(self)
    self.m_hp = 0
    -- 同帧多发子弹击中时，把伤害排队，逐 tick 应用，避免数字跳档。
    self.m_pendingDamage = 0
    self.m_damageTickTimer = 0
end

function PaoKuBlock:parseParam(param)
    PaoKuBlock.super.parseParam(self, param)
    self.m_hp = param.value
    self.m_startPos = cc.p(param.startPos.x, param.startPos.y)
    self.m_pendingDamage = 0
    self.m_damageTickTimer = 0
end

--- 子弹命中：只把伤害入队，真正的 hp / 数字 / 翻色都交给 drainPendingDamage 逐 tick 处理。
--- 这样同一帧多发子弹打中：5 → 4 → 3 → ... 一档一档跳，不会从 5 直接跳到 2。
function PaoKuBlock:onCollisionBullet(bullet)
    -- local damage = bullet:getConfigType("hurt")
    self.m_pendingDamage = (self.m_pendingDamage or 0) + 1
end

--- 每帧由 PaoKuBlockUpdateCom 驱动：累积 dt，达到 DAMAGE_TICK_INTERVAL 就 drain 1 点。
--- DAMAGE_TICK_INTERVAL 设为 0 时退化为「每帧最多 drain 1」（仍能拆开同帧多发）。
function PaoKuBlock:drainPendingDamage(dt)
    if not self.m_pendingDamage or self.m_pendingDamage <= 0 then return end
    if DAMAGE_TICK_INTERVAL <= 0 then
        self:_applyOneDamage()
        return
    end
    self.m_damageTickTimer = (self.m_damageTickTimer or 0) + dt
    while self.m_pendingDamage > 0 and self.m_damageTickTimer >= DAMAGE_TICK_INTERVAL do
        self.m_damageTickTimer = self.m_damageTickTimer - DAMAGE_TICK_INTERVAL
        self:_applyOneDamage()
    end
end

--- 真正 drain 1 点伤害：hp+1，跨过 0 时翻色，刷数字。
function PaoKuBlock:_applyOneDamage()
    self.m_pendingDamage = self.m_pendingDamage - 1
    local sprite = self:getCom("PaoKuSprite")
    local hp = self.m_hp
    self.m_hp = self.m_hp + 1
    if self.m_hp >= 0 and hp < 0 then
        if self.m_hp == 0 then
            self.m_hp = 1
        end
        sprite:setSpriteFrame(self:getConfigType("changeSpriteName"))
    end
    local numberCom = self:getCom("PaoKuBlockNumber")
    numberCom:setNumber(self.m_hp)
end

function PaoKuBlock:onCollisionSoldier()
    self:setState(PaoKuCommon.BarrierState.Dead)
    self:showDeadAnimation()
end

function PaoKuBlock:showDeadAnimation()
    local sprite = self:getCom("PaoKuSprite")
    sprite:setAnimationWithCallback(self.m_system:getDeadAnimationFrames(), PaoKuCommon.Speed, function ()
        self.m_system:recycleBlock(self)
    end)
end

function PaoKuBlock:getHp()
    return self.m_hp
end

return PaoKuBlock