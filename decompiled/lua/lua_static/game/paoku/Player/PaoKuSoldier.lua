local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGamePlayer = Drequire("game.paoku.Player.PaoKuGamePlayer")
local PaoKuSoundUtil = Drequire("game.paoku.CommonUtil.PaoKuSoundUtil")
local PaoKuSoldier = class("PaoKuSoldier", PaoKuGamePlayer)

function PaoKuSoldier:create(ctrl, system, config)
    local soldier = PaoKuSoldier.new(ctrl, system)
    soldier:init(config)
    return soldier
end

function PaoKuSoldier:ctor(ctrl, system, config)
    PaoKuSoldier.super.ctor(self, ctrl)
    self.m_system = system
    self.m_sideOffset = cc.p(0, 0)
    self.m_startPos = cc.p(0, 0)
    self.m_speed = 0
    self.m_t = 0
    self.m_tFire = 0
    self.m_inFire = false
    self.m_isShowFireEffect = false
    self.m_direction = PaoKuCommon.MoveDirection.No
end

function PaoKuSoldier:init(config)
    self:resetData()
    self:setConfig(config) 
    self:parseParam(config)
end

-- 与 PaoKuGameEnemy:cacheComRefs / PaoKuBullet:cacheComRefs 同思路：
-- 把 update / move / shoot / fire 各路径里反复 getCom 的两个 com 一次性写到自身字段，
-- 后续 self.m_spriteCom / self.m_fireSpriteCom 取，避免每帧多次 m_com[key] hash 查找。
function PaoKuSoldier:cacheComRefs()
    self.m_spriteCom     = self:getCom("PaoKuSoldierSpriteCom")
    self.m_fireSpriteCom = self:getCom("PaoKuSoldierFireSpriteCom")
end

function PaoKuSoldier:resetData()
    PaoKuSoldier.super.resetData(self)
    self.m_sideOffset = cc.p(0, 0)
    self.m_startPos = cc.p(0, 0)
    self.m_speed = 0
    self.m_t = 0
    self.m_tFire = 0
    self.m_inFire = false
    self.m_isShowFireEffect = false
    self.m_direction = PaoKuCommon.MoveDirection.No
    self.m_blockSpawnImmunityFrames = 0
end

--- 板子加兵：短期内忽略与 hp<0 灭队板的碰撞结算
function PaoKuSoldier:setBlockSpawnImmunityFrames(n)
    self.m_blockSpawnImmunityFrames = n or 0
end

function PaoKuSoldier:tickBlockSpawnImmunity()
    if self.m_blockSpawnImmunityFrames and self.m_blockSpawnImmunityFrames > 0 then
        self.m_blockSpawnImmunityFrames = self.m_blockSpawnImmunityFrames - 1
    end
end

function PaoKuSoldier:shouldIgnoreNegativeBlockCollision()
    return self.m_blockSpawnImmunityFrames and self.m_blockSpawnImmunityFrames > 0
end

function PaoKuSoldier:parseParam(param)
    PaoKuSoldier.super.parseParam(self, param)
    self.m_speed = param.speed
    self.m_startPos = cc.p(param.startPos.x, param.startPos.y)
    self.m_currentPos = cc.p(self.m_startPos.x, self.m_startPos.y)
    self.m_direction = param.direction
end

function PaoKuSoldier:setSideOffset(pos1, pos2)
    self.m_sideOffset.x = pos1.x - self.m_currentPos.x
    self.m_sideOffset.y = pos2.x - self.m_currentPos.x
end

function PaoKuSoldier:resetShoot()
    self.m_t = 0
    self.m_tFire = 0
    self.m_inFire = false
    local sprite = self.m_spriteCom or self:getCom("PaoKuSoldierSpriteCom")
    sprite:stopAllAnimation()
end

function PaoKuSoldier:setStartPos(pos)
    self.m_startPos = pos
    local sprite = self.m_spriteCom or self:getCom("PaoKuSoldierSpriteCom")
    sprite:setPosition(self.m_startPos)
end

function PaoKuSoldier:move(offset, direction)
    local pos = cc.p(self.m_currentPos.x, self.m_currentPos.y)
    self.m_currentPos = cc.pAdd(self.m_startPos, offset)
    local config = self.m_gameCtrl:getMapConfig()
    local size = self:getSize()
    if self.m_currentPos.x - size.width / 2 < config.leftPos.x - self.m_sideOffset.x then
        self.m_currentPos.x = config.leftPos.x - self.m_sideOffset.x + size.width / 2
    end
    if self.m_currentPos.x + size.width / 2 > config.rightPos.x - self.m_sideOffset.y then
        self.m_currentPos.x = config.rightPos.x - self.m_sideOffset.y - size.width / 2
    end
    local sprite = self.m_spriteCom or self:getCom("PaoKuSoldierSpriteCom")
    local fireSprite = self.m_fireSpriteCom or self:getCom("PaoKuSoldierFireSpriteCom")
    sprite:setPosition(self.m_currentPos)
    fireSprite:setSpritePosition(self.m_currentPos)
    if self.m_direction ~= direction and direction ~= PaoKuCommon.MoveDirection.No then
        self.m_direction = direction
        sprite:setAnimation("move")
    end
    return cc.pSub(self.m_currentPos, pos)
end

function PaoKuSoldier:getDirection()
    return self.m_direction
end

function PaoKuSoldier:stopMove()
    local sprite = self.m_spriteCom or self:getCom("PaoKuSoldierSpriteCom")
    sprite:upDateStopMove(self.m_direction, self.m_inFire)
    self.m_direction = PaoKuCommon.MoveDirection.No
end

function PaoKuSoldier:shooting(data)
    local size = self:getSize()
    local bullet_offset = cc.pMul(self:getFireBulletOffset(), self.m_scale)
    local offset = cc.pAdd(self.m_currentPos, bullet_offset)
    self.m_gameCtrl:createBullet(data.index, offset)
end

function PaoKuSoldier:update(mt, dt)
    local data = self.m_system:getBulletData()
    local level = self.m_system:getWeaponLevel()
    local shootOffsetTime = PaoKuCommon.WeaponConfig[level].shootOffsetTime

    if mt >= data.attackSpeed then
        if shootOffsetTime <= 0 then
            self:shooting(data)
            self:showFireEffectRepeat(data)
            -- N 个士兵同帧开火只想要一道枪声，不要叠成混响
            PaoKuSoundUtil.play(SoundName.paoku_weapon_4)
        else
            self.m_tFire = 0
            self.m_inFire = true
            self:showFireAni()
            PaoKuSoundUtil.play(SoundName["paoku_weapon_" .. level])
        end
    end

    if self.m_inFire then
        local effectIndex = data.effect
        local fireOffsetTime = PaoKuCommon.BulletEffectConfig[effectIndex].fireOffsetTime
        self.m_tFire = self.m_tFire + dt
        if self.m_tFire >= shootOffsetTime + fireOffsetTime then
            self.m_tFire = 0
            self:shooting(data)
            self.m_inFire = false
            self.m_isShowFireEffect = false
            return
        end
        if self.m_tFire >= fireOffsetTime and not self.m_isShowFireEffect then
            self.m_isShowFireEffect = true
            self:showFireEffect(data)
        end
    end
end

function PaoKuSoldier:getHpPercent()
    return self.m_hp / self:getConfigType("hp")
end

function PaoKuSoldier:beAttacked(enemy)
    PaoKuSoldier.super.beAttacked(self, enemy)
    if self.m_hp <= 0 then
        self:destory()
        self.m_system:recycleSoldier(self)
    end
end

function PaoKuSoldier:destory()
    self:setState(PaoKuCommon.PlayerState.Dead)
    local function destroyCallback(event)
        self:recycle()
        self.m_system:onPlayerDead(self)
    end
    destroyCallback()
    -- local arrayFrame = self.m_system:getAnimationFrames(self:getAnimationFrameKey("move"))
    -- self:getCom("PaoKuSprite"):setAnimationWithCallback(arrayFrame, PaoKuCommon.Speed, destroyCallback)
end

function PaoKuSoldier:getId()
    return self:getConfigType("id")
end

function PaoKuSoldier:showFireAni()
    if self.m_direction ~= PaoKuCommon.MoveDirection.No then
        return
    end
    local sprite = self.m_spriteCom or self:getCom("PaoKuSoldierSpriteCom")
    sprite:setAnimationOnce("attack")
end

function PaoKuSoldier:showFireEffect(data)
    local fireSprite = self.m_fireSpriteCom or self:getCom("PaoKuSoldierFireSpriteCom")
    fireSprite:showFire(data.effect, self:getFireBulletOffset(), self:getFireAnchorPoint(data))
end

function PaoKuSoldier:showFireEffectRepeat(data)
    local fireSprite = self.m_fireSpriteCom or self:getCom("PaoKuSoldierFireSpriteCom")
    fireSprite:showFireRepeat(data.effect, self:getFireBulletOffset(), self:getFireAnchorPoint(data))
end

function PaoKuSoldier:upDateInitAnimation(level)
    local sprite = self.m_spriteCom or self:getCom("PaoKuSoldierSpriteCom")
    sprite:upDateInitAnimation(self.m_direction, level)
    sprite:showLevelUpEffect()
end

function PaoKuSoldier:showAppearEffect()
    local sprite = self.m_spriteCom or self:getCom("PaoKuSoldierSpriteCom")
    sprite:showAppearEffect()
end

---辅助方法

function PaoKuSoldier:getWeaponLevel()
    return self.m_system:getWeaponLevel()
end

function PaoKuSoldier:getFireBulletOffset()
    local level = self:getWeaponLevel()
    if self.m_direction == PaoKuCommon.MoveDirection.No then
        return PaoKuCommon.WeaponConfig[level].bulletUpOffset
    end
    return PaoKuCommon.WeaponConfig[level].bulletMoveOffset
end

function PaoKuSoldier:getFireAnchorPoint(data)
    local effectIndex = data.effect
    if self.m_direction == PaoKuCommon.MoveDirection.No then
        return PaoKuCommon.BulletEffectConfig[effectIndex].anchorPoint
    end
    return PaoKuCommon.BulletEffectConfig[effectIndex].anchorPoint
end

function PaoKuSoldier:getAnimationFrameKey(action)
    local key = "@"
    if action == "move" then
        key = self.m_direction == PaoKuCommon.MoveDirection.Left and "@L" or "@R"
    end
    local level = self.m_system:getWeaponLevel()
    key = self.m_config.name.."_Lv"..tostring(level)..key..action
    return key
end

function PaoKuSoldier:getAnimationFrames(name)
    return self.m_system:getAnimationFrames(self:getAnimationFrameKey(name))
end

function PaoKuSoldier:getFireAnimationFrames(index, name)
    return self:getGameCtrl():getBulletAnimationFrames(index, name)
end

function PaoKuSoldier:getUpEffectLayer()
    return self.m_gameCtrl:getUpEffectLayer()
end

function PaoKuSoldier:getDownEffectLayer()
    return self.m_gameCtrl:getDownEffectLayer()
end

return PaoKuSoldier