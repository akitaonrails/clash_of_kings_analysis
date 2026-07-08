local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameEnemy = Drequire("game.paoku.Enemy.PaoKuGameEnemy")
local PaoKuSoundUtil = Drequire("game.paoku.CommonUtil.PaoKuSoundUtil")
local PaoKuShield = class("PaoKuShield", PaoKuGameEnemy)

function PaoKuShield:create(ctrl, system, config)
    local enemy = PaoKuShield.new(ctrl, system)
    enemy:init(config)
    return enemy
end

function PaoKuShield:ctor(ctrl, system, config)
    PaoKuShield.super.ctor(self, ctrl)
    self.m_system = system
    self.m_t = 0
    self.m_startPos = cc.p(0, 0)
    self.m_direction = PaoKuCommon.EnemyMoveDirection.Down
end

function PaoKuShield:resetData()
    PaoKuShield.super.resetData(self)
    self.m_t = 0
    self.m_startPos = cc.p(0, 0)
    self.m_direction = PaoKuCommon.EnemyMoveDirection.Down
    self.m_pendingDirection = nil
    self.m_pendingDirectionCount = 0
end

function PaoKuShield:parseParam(param)
    PaoKuShield.super.parseParam(self, param)
    self.m_startPos = cc.p(param.startPos.x, param.startPos.y)
end

function PaoKuShield:init(config)
    self:resetData()
    self:setConfig(config) 
    self:parseParam(config)
    self:setRotation(config, self.m_startPos)
end

function PaoKuShield:getSystem()
    return self.m_system
end

function PaoKuShield:update(dt)
    local fun = self.m_fun["update"]
    fun(self, dt)
end

function PaoKuShield:setStateWithAnimation(state, setAni, resetDirection)
    local time = PaoKuCommon.Speed*2
    if self:isState(PaoKuCommon.EnemyState.appear) then
        self.m_t = 0
    elseif self:isState(PaoKuCommon.EnemyState.move) then
        self.m_t = 0
    elseif self:isState(PaoKuCommon.EnemyState.attack) then
        self.m_t = 0
    end
    self:setState(state)
    if resetDirection then
        self.m_direction = PaoKuCommon.EnemyMoveDirection.Down
    end
    local sprite = self.m_spriteAnim or self:getCom("PaoKuSprite")
    if setAni and sprite then
        local frame = self.m_system:getAnimationFrames(self:getAnimationFramesKey(state))
        sprite:setAnimation(frame, time)
        if state == PaoKuCommon.EnemyState.attack and self:getConfigType("attackAnchorPoint") then
            sprite:setAnchorPoint(self:getConfigType("attackAnchorPoint"))
        else
            sprite:setAnchorPoint(self:getConfigType("spAnchorPoint"))
        end
    end
end

function PaoKuShield:getAnimationFramesKey(state)
    if state == PaoKuCommon.EnemyState.move or state == PaoKuCommon.EnemyState.appear then
        return self.m_config.name..""..self:getDirectionStr(self.m_direction).."move"
    elseif state == PaoKuCommon.EnemyState.attack then
        return self.m_config.name.."@attack"
    elseif state == PaoKuCommon.EnemyState.dead then
        return self.m_config.name.."@dead"
    end
end

function PaoKuShield:getDirectionStr(direction)
    if direction == PaoKuCommon.EnemyMoveDirection.Left then
        return "@L"
    elseif direction == PaoKuCommon.EnemyMoveDirection.Right then
        return "@R"
    else
        return "@"
    end
end

function PaoKuShield:onCollisionBullet(bullet)
    local hurt = bullet:getConfigType("hurt")
    self.m_hp = self.m_hp - hurt
    self.m_gameCtrl:onHit(self, -hurt, self.m_hp <= 0)
    if self.m_hp <= 0 then
        self:dead(function()
            self.m_system:recycleEnemy(self)
            self.m_system:onEnemyDead(self)
        end)
    end
end

function PaoKuShield:dead(callback)
    self:setState(PaoKuCommon.EnemyState.dead)
    local sprite = self.m_spriteAnim or self:getCom("PaoKuSprite")
    if sprite then

        local frame = self.m_system:getAnimationFrames(self:getAnimationFramesKey(PaoKuCommon.EnemyState.dead))
        sprite:setAnimationWithCallback(frame, PaoKuCommon.Speed*2, callback)
        sprite:setAnchorPoint(self:getConfigType("spAnchorPoint"))
        -- 一波 AOE 同帧多敌人死亡，节流到单次音效
        PaoKuSoundUtil.play(SoundName.paoku_enemy_dead)
    end
end

function PaoKuShield:recycle()
    PaoKuShield.super.recycle(self)
    self.m_gameCtrl:recycleHpBar(self)
end

function PaoKuShield:getHpBarOffset()
    local hpBarOffset = self:getConfigType("hpBarOffset")
    return cc.p(hpBarOffset.x * self.m_scale, hpBarOffset.y * self.m_scale)
end

-- 连续请求同一新方向达到该帧数才真正切换，消除左右微抖引起的 setAnimation 重建
local DIRECTION_HYSTERESIS = 2

function PaoKuShield:setDirection(direction)
    if self.m_direction == direction then
        self.m_pendingDirection = nil
        self.m_pendingDirectionCount = 0
        return
    end

    if direction == self.m_pendingDirection then
        self.m_pendingDirectionCount = (self.m_pendingDirectionCount or 0) + 1
    else
        self.m_pendingDirection = direction
        self.m_pendingDirectionCount = 1
    end

    if self.m_pendingDirectionCount < DIRECTION_HYSTERESIS then
        return
    end

    self.m_pendingDirection = nil
    self.m_pendingDirectionCount = 0
    self.m_direction = direction
    if self:isState(PaoKuCommon.EnemyState.move) then
        self:setStateWithAnimation(PaoKuCommon.EnemyState.move, true)
    end
end

function PaoKuShield:isCanCollisionOther()
    return not self:isState(PaoKuCommon.EnemyState.dead) and not self:isState(PaoKuCommon.EnemyState.appear)
end

return PaoKuShield