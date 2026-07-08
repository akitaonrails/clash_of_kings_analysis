local SingleLinkedList = require("game.paoku.CommonUtil.SingleLinkedList")
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuSoundUtil = Drequire("game.paoku.CommonUtil.PaoKuSoundUtil")

local PaoKuBulletSystem = class("PaoKuBulletSystem")

function PaoKuBulletSystem:create(ctrl)
    local com = PaoKuBulletSystem.new()
    com:init(ctrl)
    return com
end

function PaoKuBulletSystem:init(ctrl)
    self.m_ctrl = ctrl
    self.m_bulletList = SingleLinkedList.new()
    self.m_bulletCach = {}
    
    self:updateConfig()
end

function PaoKuBulletSystem:updateConfig()
    for index, value in ipairs(PaoKuCommon.BulletConfig) do
        local config = self.m_ctrl:getConfigByType(PaoKuCommon.ConfigurationType.Bullet)
        if config and config[index] then
            value.speed = tonumber(config[index].speed)
            value.attackSpeed = tonumber(config[index].attackSpeed)
            value.hurt = tonumber(config[index].hurt)
            value.distance = tonumber(config[index].distance)
            value.crit = tonumber(config[index].crit)
            value.critRate = tonumber(config[index].critRate)
            value.spriteName = config[index].spriteName
            value.effect = tonumber(value.effect)
        end
    end
end

function PaoKuBulletSystem:reset()
    local array = {}
    self.m_bulletList:traverse(function(value)
        table.insert(array, value)
    end)
    for index, value in ipairs(array) do
        self:recycleBullet(value)
    end
    -- 预热 scheduler 若上一局没填完，停掉；池子 + cacheConfig 留给下一局复用
    self:_unSchedule()
end

-- ============================================================================
-- bullet 对象池 / 预热
-- 与 enemy / soldier 走完全一致的 schedule + addCache + recycle 套路：
--   1) startGameWithFileName 阶段调 schedule(totalNum)，0.02s scheduler
--   2) 每 tick 跑 _addCache()，按 bulletCreatePerTick 个/批 预建 bullet（只建 com 节点，
--      不入 m_bulletList、setVisible(false)），塞进 m_bulletCach
--   3) 填满后 unschedule
--   4) addBullet 时优先从 m_bulletCach 取，reinit 各 com 即可，零 cocos 节点创建
-- ============================================================================

function PaoKuBulletSystem:schedule(totalNum)
    if self.m_cacheEntry then return end
    if not totalNum or totalNum <= 0 then
        totalNum = PaoKuCommon.bulletPreloadSize or 0
    end
    if totalNum <= 0 then return end
    self.m_cacheSize = totalNum
    local function update(dt) self:_cacheTick(dt) end
    self.m_cacheEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0.02, false)
end

function PaoKuBulletSystem:_unSchedule()
    if self.m_cacheEntry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_cacheEntry)
        self.m_cacheEntry = nil
    end
end

function PaoKuBulletSystem:_cacheTick(dt)
    if self:_addCache() then
        self:_unSchedule()
    end
end

-- 创建期 config：BulletConfig[1] 字段叠到一份 cfg 上，再补 parentNode + 安全 startPos。
-- 之所以现在才构造（而不是 init 里）：m_ctrl:getView() 在 PaoKuGameController:ctor 阶段还没赋值，
-- 与 enemy / soldier 完全同样的考量。
function PaoKuBulletSystem:_buildCacheConfig()
    local cfg = {
        index      = 1,
        parentNode = self.m_ctrl:getView():getBulletLayer(),
        startPos   = cc.p(0, 0),
    }
    local data = PaoKuCommon.BulletConfig[cfg.index]
    for k, v in pairs(data) do cfg[k] = v end
    self.m_cacheConfig = cfg
end

function PaoKuBulletSystem:_addCache()
    local cach = self.m_bulletCach
    if #cach >= self.m_cacheSize then return true end
    if not self.m_cacheConfig then self:_buildCacheConfig() end
    local config = self.m_cacheConfig
    local batch = PaoKuCommon.bulletCreatePerTick or 4
    local remain = self.m_cacheSize - #cach
    if batch > remain then batch = remain end
    for i = 1, batch do
        local bullet = self:_buildBulletNodes(config)
        self:_hidePooledBullet(bullet)
        cach[#cach + 1] = bullet
    end
    return #cach >= self.m_cacheSize
end

-- "纯节点构造"路径：建 PaoKuBulletBlue + 3 个 com（sprite / moveToEnd / update）+ cacheComRefs。
-- 不入 m_bulletList，仅供池预填 / addBullet 池空兜底使用。
function PaoKuBulletSystem:_buildBulletNodes(config)
    local bullet = Drequire("game.paoku.Bullet.PaoKuBulletBlue"):create(self.m_ctrl, self, config)
    Drequire("game.paoku.Bullet.PaoKuBulletSpriteCom"):create(bullet, config)
    Drequire("game.paoku.Bullet.PaoKuBulletMoveToEndCom"):create(bullet, config)
    Drequire("game.paoku.Bullet.PaoKuBulletUpdateCom"):create(bullet, config)
    bullet:cacheComRefs()
    return bullet
end

function PaoKuBulletSystem:_hidePooledBullet(bullet)
    local mainSprite = bullet:getCom("PaoKuSprite")
    if mainSprite then mainSprite:setVisible(false) end
end

function PaoKuBulletSystem:updateCollision(dt)
    local removeArray = {}
    self.m_bulletList:traverse(function(value)
        if not value:isState(PaoKuCommon.BulletState.Live) then
            return
        end
        local isCollide, collisionType = self.m_ctrl:onCollisionBullet(value, dt)
        if isCollide then
            local hurt = -value:getConfigType("hurt")
            local isCrit = value.m_config.isCrit
            if collisionType ~= PaoKuCommon.CollisionType.Block then
                self.m_ctrl:showNumber(hurt, value:getPosition(), isCrit)
            end
            value:onCollision()
            -- 满屏弹幕一帧能触发 10+ 次同名音效；走节流避免堆积播放
            PaoKuSoundUtil.play(SoundName.paoku_bullet_hit)
        end
    end)
    for index, value in ipairs(removeArray) do
        self.m_bulletList:removeByValue(value)
        table.insert(self.m_bulletCach, value)
        value:recycle()
    end
end

function PaoKuBulletSystem:updateMove(dt)
    local removeArray = {}
    self.m_bulletList:traverse(function(value)
        if not value:isState(PaoKuCommon.BulletState.Live) then
            return
        end
        local com = value:getCom("PaoKuBulletUpdateCom")
        com:update(dt)
        if value:isMoveEnd() then
            table.insert(removeArray, value)
        end
    end)
    for index, value in ipairs(removeArray) do
        self:recycleBullet(value)
    end
end

function PaoKuBulletSystem:addBullet(config)
    local data  = PaoKuCommon.BulletConfig[config.index]
    for index, value in pairs(data) do
        config[index] = value
    end
    local bullet = nil
    if #self.m_bulletCach > 0 then
        -- 池里 pop 一只复用：所有 com 实例 + 底层 cc.Sprite 节点都保留，重新 init 即可。
        -- PaoKuBulletSpriteCom:init → PaoKuSprite:init 走 setSpriteFrame + setVisible(true) 复用分支，
        -- 零 addChild、零 createSprite，自然恢复可见。
        bullet = table.remove(self.m_bulletCach, #self.m_bulletCach)
        bullet:init(config)
        bullet:getCom("PaoKuBulletSpriteCom"):init(bullet, config)
        bullet:getCom("PaoKuBulletMoveToEndCom"):init(bullet, config)
        bullet:getCom("PaoKuBulletUpdateCom"):init(bullet, config)
    else
        bullet = self:_buildBulletNodes(config)
    end
    self:setCritConfig(bullet)
    -- 缓存 com 引用，BulletUpdateCom 每帧 update 不必再走 getCom 的 hash 查找
    bullet:cacheComRefs()
    -- 缓存 node 以便 O(1) 删除：BulletSystem 每帧 add/recycle 量很大，
    -- 老版本 removeByValue 是 O(B)，N 个子弹整帧退化成 O(B²)。
    bullet.m_listNode = self.m_bulletList:insertAtTail(bullet)
end

function PaoKuBulletSystem:setCritConfig(bullet)
    local isCrit = false
    if self:isCrit(bullet.m_config.critRate) then
        isCrit = true
        bullet.m_config.hurt = tonumber(bullet.m_config.crit)
    end
    bullet.m_config.isCrit = isCrit
end

function PaoKuBulletSystem:isCrit(rate)
    local r = rate / 100
    if r <= 0 then return false end
    if r >= 1 then return true end
    local random = math.random()
    return random < r
end

function PaoKuBulletSystem:recycleBullet(barrel)
    -- O(1)：用 addBullet 时缓存的 node；fallback 保险走 removeByValue（不应触发）
    if barrel.m_listNode then
        self.m_bulletList:removeNode(barrel.m_listNode)
        barrel.m_listNode = nil
    else
        self.m_bulletList:removeByValue(barrel)
    end
    -- 归还前先隐藏：PaoKuSprite:recycle 已经做了 setVisible(false)（barrel:recycle 内部触发），
    -- 这里只是兜底，避免 onCollision 之后子弹还留在屏幕上一帧
    barrel:recycle()
    table.insert(self.m_bulletCach, barrel)
end

function PaoKuBulletSystem:getAnimationFrames(effect, key)
    if not self.m_frames then
        self.m_frames = {}
    end
    if not self.m_frames[effect] then
        self.m_frames[effect] = {}
    end
    if not self.m_frames[effect][key] then
        self.m_frames[effect][key] = {}
    else
        return self.m_frames[effect][key]
    end

    local startIndex = 0
    local endIndex = 50
    if effect == 3 then
        endIndex = 5
    end

    for i = startIndex, endIndex do
        local sprName = "bullet"..tostring(effect).."_"..key.."_"..i..".png"
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        if sf then
            table.insert(self.m_frames[effect][key], sf)
        else
            break
        end
    end

    return self.m_frames[effect][key]
end

function PaoKuBulletSystem:getBulletData(index)
    return PaoKuCommon.BulletConfig[index]
end

return PaoKuBulletSystem