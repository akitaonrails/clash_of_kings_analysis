local SingleLinkedList = require("game.paoku.CommonUtil.SingleLinkedList")
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")

local PaoKuPlayerSystem = class("PaoKuPlayerSystem")

function PaoKuPlayerSystem:create(ctrl)
    local com = PaoKuPlayerSystem.new()
    com:init(ctrl)
    return com
end

function PaoKuPlayerSystem:init(ctrl)
    self.m_ctrl = ctrl
    self.m_isOver = false
    self.m_soldierCreateIndex = 0
    -- 死亡士兵归还的阵型槽位；addSoldier 优先复用，避免 m_soldierCreateIndex 只增不减导致增兵板失效
    self.m_freeSlotIndices = {}
    self.m_direction = PaoKuCommon.MoveDirection.No
    self.m_soldierList = SingleLinkedList.new()
    self.m_removeArray = {}
    -- soldier 对象池：addCache 预填、回收时归还、acquire 时复用。
    -- 与 enemy 走完全同一套模式（m_enemyCachMap + schedule + recycle）。
    self.m_soldierCach = {}
    -- 默认从 1 起：addCache 走在 initSoldier 之前，spriteCom:init → upDateInitAnimation →
    -- setIdle → isContinuousAttack 会读 PaoKuCommon.WeaponConfig[m_weaponLevel].shootOffsetTime；
    -- 0 在 WeaponConfig 里查不到（表是 1-indexed）→ nil → 报错。给 1 是任何关卡都至少存在的安全值。
    -- 后续 PaoKuGameController:initSoldier 会调 setWeaponLevel(level) 覆盖成关卡实际等级。
    self.m_weaponLevel = 1
    -- m_tByRow[k] = 第 k 排（1-based）当前的射击 t，每帧 += dt，>= attackSpeed 时触发并清零。
    -- 行划分由 setSoldierPos 按 soldierPos[i].pos.y 去重得到；rowCount = unique y 个数。
    -- m_rowCount = 0 时 update 走单节拍兜底分支（与原版行为一致），保证异常路径不挂。
    self.m_tByRow   = {}
    self.m_rowCount = 0
    self.m_t = 0           -- 仅保留给单节拍 fallback 路径用
    self.m_firstFire = true

    self:updateConfig()
    self:initSoldierPos()
end

function PaoKuPlayerSystem:updateConfig()
    for index, value in ipairs(PaoKuCommon.SoldierConfig) do
        local config = self.m_ctrl:getConfigByType(PaoKuCommon.ConfigurationType.Player)
        if config and config[index] then
            value.hp = tonumber(config[index].hp)
        end
    end
end

function PaoKuPlayerSystem:initSoldierPos()
    Drequire("game.paoku.Player.PaoKuSoldierPos"):create(self)
end

function PaoKuPlayerSystem:reset()
    -- 重开关卡时 m_soldierList 里可能仍有活兵（resetGame 不一定先 destoryAllSoldier），
    -- 全部排进 removeArray，由 removeDeadSoldier 统一摘 list + 回池 + 回 HpBar；
    -- 否则这些 soldier 节点会游离在 view 上，下一局 createSoldier 拿不到、池外也无人持有。
    if self.m_soldierList then
        self.m_soldierList:traverse(function(value)
            self.m_removeArray[#self.m_removeArray + 1] = value
        end)
    end
    self:removeDeadSoldier()
    self.m_isOver = false
    self.m_soldierCreateIndex = 0
    self.m_freeSlotIndices = {}
    self.m_soldierCenterPos = nil
    self.m_direction = PaoKuCommon.MoveDirection.No
    self.m_t = 0
    self.m_firstFire = true
    -- row 节拍：重新按当前 bulletData.attackSpeed 算一次（bulletData 不变就是同样的相位）。
    -- 若关卡重开后会再走 initSoldier → setBulletData，那时 _initRowFire 也会再触发一次，OK。
    self:_initRowFire(self.m_bulletData and self.m_bulletData.attackSpeed or nil)
    -- 关卡重开：若上一局还没填满池子，停掉 scheduler；池子 + cacheConfig 留着供下一局复用
    -- （soldier 节点已挂在 view layer 上、隐藏状态；下一局会被 reinit 覆盖，没问题）。
    self:_unSchedule()
end

--- 把每个 pos 按 pos.y 去重得到行号（1-based，rowId=1 是「最前排=迎敌排」）。
--- 同时把 rowId 写回 array[i] 上，createSoldier 时取出来塞给 soldier.m_rowId。
---
--- 注意"前排"的方向：paoku 里敌人从屏幕顶部下落、玩家在底部，玩家阵型里"前排"指
--- 离敌人最近的一排，也就是 y 最大那排（参考 PaoKuEnemySystem:_getEnemyTrackInfo 用
--- frontY = max(soldier.y) 定义前排）。因此这里按 y 降序得 rowId。
function PaoKuPlayerSystem:setSoldierPos(array)
    self.m_soldierPos = array
    if not array or #array == 0 then
        self.m_rowCount = 0
        self:_initRowFire(nil)
        return
    end
    -- 收集 unique y，按 y 降序：rowId=1 是 y 最大=最前排（迎敌排）
    local seen, ys = {}, {}
    for _, item in ipairs(array) do
        local y = item.pos.y
        if not seen[y] then
            seen[y] = true
            ys[#ys + 1] = y
        end
    end
    table.sort(ys, function(a, b) return a > b end)
    local yToRow = {}
    for i, y in ipairs(ys) do
        yToRow[y] = i
    end
    self.m_rowCount = #ys
    for _, item in ipairs(array) do
        item.rowId = yToRow[item.pos.y]
    end
    -- bulletData 通常还没设，这里给 nil 让 _initRowFire 等 setBulletData 时再触发
    self:_initRowFire(self.m_bulletData and self.m_bulletData.attackSpeed or nil)
end

--- 重建 m_tByRow：第一发同帧开火按 frontRowFiresFirst 决定的顺序波次出现，
--- 之后每排都是稳定的 attackSpeed 周期。
--- attackSpeed 或 rowCount 不可用时清空 m_tByRow，update 走单节拍 fallback。
function PaoKuPlayerSystem:_initRowFire(attackSpeed)
    local R = self.m_rowCount or 0
    if not attackSpeed or attackSpeed <= 0 or R <= 0 then
        self.m_tByRow = {}
        return
    end
    local delay = PaoKuCommon.rowFireDelay or 0
    -- clamp：避免相邻 (R-1)*delay 累计跨过整个攻击周期，否则某些排第一发要等下一个周期才出
    if R > 1 then
        local maxDelay = attackSpeed / R
        if delay > maxDelay then delay = maxDelay end
    else
        delay = 0
    end
    local frontFirst = PaoKuCommon.frontRowFiresFirst
    if frontFirst == nil then frontFirst = true end

    -- rowId 1 = 最前排（y 大、迎敌排）；R = 最后排（y 小、靠近玩家中心）
    -- phase = 该排第一发要延迟多少秒；初始 mt = attackSpeed - phase
    --   → phase=0 的排（先射）初始 mt 已经满，第一帧就触发；
    --   → phase 越大初始 mt 越小，等差对应"波次后传"。
    local arr = {}
    for rowId = 1, R do
        local order
        if frontFirst then
            order = rowId - 1            -- 前排先射：rowId 1（前）→ 0， rowId R（后）→ R-1
        else
            order = R - rowId            -- 后排先射：rowId R（后）→ 0， rowId 1（前）→ R-1
        end
        arr[rowId] = attackSpeed - order * delay
    end
    self.m_tByRow = arr
end

-- ============================================================================
-- soldier 对象池 / 预热
--
-- 与 PaoKuEnemySystem:schedule / addCache 走完全一致的套路：
--   1) startGameWithFileName 阶段调 schedule(totalNum)，启动 0.02s scheduler；
--   2) 每 tick 跑 _addCache()，按 PaoKuCommon.soldierCreatePerTick 个/批 预建 soldier
--      （只建 com 节点，不入 m_soldierList、不加 HpBar、不播 appear、setVisible(false)），
--      塞进 m_soldierCach；
--   3) 池子填满后 unschedule；
--   4) 玩家 addSoldier 时 createSoldier 优先从 m_soldierCach 取，重新 init 各 com 即可，
--      不再触发任何 cocos 节点 / spine 加载。
--
-- 池子大小默认按 #m_soldierPos（关卡可能用到的最大 soldier 数）算；调用方也可以传别的。
-- ============================================================================

function PaoKuPlayerSystem:schedule(totalNum)
    if self.m_cacheEntry then return end
    if not totalNum or totalNum <= 0 then
        totalNum = self.m_soldierPos and #self.m_soldierPos or 0
    end
    if totalNum <= 0 then return end
    self.m_cacheSize = totalNum
    local function update(dt) self:_cacheTick(dt) end
    self.m_cacheEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0.02, false)
end

function PaoKuPlayerSystem:_unSchedule()
    if self.m_cacheEntry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_cacheEntry)
        self.m_cacheEntry = nil
    end
end

function PaoKuPlayerSystem:_cacheTick(dt)
    if self:_addCache() then
        self:_unSchedule()
    end
end

-- 与 enemy 的 _buildCacheConfig 同思路：组装一份"创建期 config"，addCache 期间所有 soldier
-- 都用这份。注意必须在 schedule 真正开始时才构造（m_ctrl:getView() 此时已就绪），
-- 不能放 init 里 —— 那时 view 还没赋值。
function PaoKuPlayerSystem:_buildCacheConfig()
    local cfg = {
        parentNode = self.m_ctrl:getView():getPlayerLayer(),
        index      = 1,
        idx        = 0,
        startPos   = cc.p(0, 0),
        zIndex     = 0,
        direction  = PaoKuCommon.MoveDirection.No,
    }
    local template = PaoKuCommon.SoldierConfig[cfg.index]
    for k, v in pairs(template) do cfg[k] = v end
    self.m_cacheConfig = cfg
end

function PaoKuPlayerSystem:_addCache()
    local cach = self.m_soldierCach
    if #cach >= self.m_cacheSize then return true end
    if not self.m_cacheConfig then self:_buildCacheConfig() end
    local config = self.m_cacheConfig
    local batch = PaoKuCommon.soldierCreatePerTick or 2
    local remain = self.m_cacheSize - #cach
    if batch > remain then batch = remain end
    for i = 1, batch do
        local soldier = self:_buildSoldierNodes(config)
        self:_hidePooledSoldier(soldier)
        cach[#cach + 1] = soldier
    end
    return #cach >= self.m_cacheSize
end

-- "纯节点构造"路径：建 PaoKuSoldier + PaoKuSoldierSpriteCom（含 PaoKuSprite/PaoKuShadow）
-- + PaoKuSoldierFireSpriteCom + cacheComRefs。不入 m_soldierList、不加 HpBar、不播特效。
-- 用于 addCache 预热，也作为 createSoldier 池空时的兜底。
function PaoKuPlayerSystem:_buildSoldierNodes(config)
    local soldier = Drequire("game.paoku.Player.PaoKuSoldier"):create(self.m_ctrl, self, config)
    Drequire("game.paoku.Player.PaoKuSoldierSpriteCom"):create(soldier, config)
    local fireSpConfig = {
        startPos   = config.startPos,
        parentNode = self.m_ctrl:getView():getBulletLayer(),
    }
    Drequire("game.paoku.Player.PaoKuSoldierFireSpriteCom"):create(soldier, fireSpConfig)
    soldier:cacheComRefs()
    return soldier
end

-- 池内 soldier 复用时：用新 config 把各 com 重新 init 一遍，等价于"换一个身份继续用"。
-- 注意 com 实例本身保留（PaoKuSprite / PaoKuShadow / PaoKuSoldierFireSprite 的 m_sprite
-- / m_shadow 也保留），各自的 init 内部都是 "if not self.m_sprite then create else
-- setSpriteFrame" 套路，复用已有节点。
function PaoKuPlayerSystem:_reinitSoldierNodes(soldier, config)
    soldier:init(config)
    soldier:getCom("PaoKuSoldierSpriteCom"):init(soldier, config)
    local fireSpConfig = {
        startPos   = config.startPos,
        parentNode = self.m_ctrl:getView():getBulletLayer(),
    }
    soldier:getCom("PaoKuSoldierFireSpriteCom"):init(soldier, fireSpConfig)
    soldier:cacheComRefs()
end

-- 池里的 soldier 必须先不可见，避免预热阶段在屏幕上闪出一堆站着的兵 / spine 特效。
-- 只动 visibility，不动 transform，等真正 acquire 时再 setPosition 到正确位置。
function PaoKuPlayerSystem:_hidePooledSoldier(soldier)
    local mainSprite = soldier:getCom("PaoKuSprite")
    if mainSprite then mainSprite:setVisible(false) end
    local shadow = soldier:getCom("PaoKuShadow")
    if shadow and shadow.m_shadow then shadow.m_shadow:setVisible(false) end
    local fs = soldier:getCom("PaoKuSoldierFireSprite")
    if fs then fs:setVisible(false) end
    -- 预加载 config.startPos=(0,0)，spine 若可见会堆在左下角
    local spineKeys = { "PaoKuSpine", "PaoKuLevelUpDownSpine", "PaoKuSoldierAppearSpine" }
    for _, key in ipairs(spineKeys) do
        local spine = soldier:getCom(key)
        if spine and spine.m_sprite then
            spine:setVisible(false)
        end
    end
end

--- 取一个可用阵型槽位：优先复用死亡士兵归还的 idx，否则顺序分配新 idx。
function PaoKuPlayerSystem:_acquireSoldierSlotIdx()
    local maxSlots = self.m_soldierPos and #self.m_soldierPos or 0
    if maxSlots <= 0 then
        return nil
    end
    local free = self.m_freeSlotIndices
    if free and #free > 0 then
        return table.remove(free)
    end
    local nextIdx = (self.m_soldierCreateIndex or 0) + 1
    if nextIdx > maxSlots then
        return nil
    end
    self.m_soldierCreateIndex = nextIdx
    return nextIdx
end

--- 士兵死亡回收时归还槽位，供后续增兵板 / addSoldier 复用。
function PaoKuPlayerSystem:_releaseSoldierSlotIdx(idx)
    if not idx then
        return
    end
    local free = self.m_freeSlotIndices
    if not free then
        free = {}
        self.m_freeSlotIndices = free
    end
    free[#free + 1] = idx
end

function PaoKuPlayerSystem:addSoldier(num, config, opts)
    opts = opts or {}
    local maxSlots = self.m_soldierPos and #self.m_soldierPos or 0
    if maxSlots <= 0 then
        return
    end
    local liveCount = self:getLiveSoldierCount()
    if liveCount >= maxSlots then
        return
    end
    local mapConfig = self.m_ctrl:getMapConfig()
    if not self.m_soldierCenterPos then
        self.m_soldierCenterPos = cc.p(mapConfig.centerX, mapConfig.bottom_y)
    end

    config.direction = self.m_direction

    local startPos = cc.p(self.m_soldierCenterPos.x, self.m_soldierCenterPos.y)
    local count = math.min(num, maxSlots - liveCount)
    local created = 0
    for i = 1, count do
        config.index = 1
        local idx = self:_acquireSoldierSlotIdx()
        if not idx then
            break
        end
        config.idx = idx
        local slot = self.m_soldierPos[config.idx]
        config.startPos = ccpAdd(startPos, slot.pos)
        config.zIndex   = slot.zIndex
        -- rowId 由 setSoldierPos 按 pos.y 算好；带给 createSoldier 写到 soldier.m_rowId
        config.rowId    = slot.rowId
        self:createSoldier(config, opts.showAppearEffect)
        created = created + 1
    end
    count = created

    -- 批量整组刷新 sideOffset：原 createSoldier 内每个 soldier 都 traverse + sort + traverse
    -- 整组一遍，桶板加 6 兵就是 6 × O(N log N)；改到 addSoldier 末尾整体只跑一次。
    -- count == 0 时上面循环没新建士兵，不需要再排。
    if count > 0 then
        self:_refreshSoldierSideOffset()
    end

    if opts.blockSpawnImmunity then
        self.m_soldierList:traverse(function(value)
            if not value:isState(PaoKuCommon.PlayerState.Live) then
                return
            end
            value:setBlockSpawnImmunityFrames(PaoKuCommon.BlockSpawnSoldierImmunityFrames)
        end)
    end

    self:setSoldierStartPos()

    if self.m_inMove then
        self.m_startPos = self.m_prevPos
    end
end

function PaoKuPlayerSystem:createSoldier(config, showAppearEffect)
    -- 原本走 clone(SoldierConfig[index]) 是为了避免污染全局模板表，但模板字段（id、hp、
    -- collisionSize、spriteName...）只读，浅拷贝就够。这里改成直接 pairs 原表把字段写进 config，
    -- 既省一次深拷贝（含嵌套 cc.size），也避免一次 table 分配 → 批量加兵时 GC 压力小很多。
    local template = PaoKuCommon.SoldierConfig[config.index]
    for index, value in pairs(template) do
        config[index] = value
    end

    -- 池优先：addCache 预填阶段已经把节点都建好放进 m_soldierCach；这里只做"复位 + 上场"。
    -- 池空时 fallback 走真正构造路径，行为完全等价。
    local soldier
    local cach = self.m_soldierCach
    if cach and #cach > 0 then
        soldier = table.remove(cach, #cach)
        self:_reinitSoldierNodes(soldier, config)
        -- 复位主 sprite / shadow / fireSprite 的 visibility（_hidePooledSoldier 之前关掉了）
        local mainSprite = soldier:getCom("PaoKuSprite")
        if mainSprite then mainSprite:setVisible(true) end
        local shadow = soldier:getCom("PaoKuShadow")
        if shadow and shadow.m_shadow then shadow.m_shadow:setVisible(true) end
        -- fireSprite 默认隐藏（SoldierFireSprite:init 里就是 setVisible(false)），不需要复位
    else
        soldier = self:_buildSoldierNodes(config)
    end

    -- 缓存 node：removeDeadSoldier 可以 O(1) removeNode
    soldier.m_listNode = self.m_soldierList:insertAtTail(soldier)

    -- 写入所在排：m_rowId 决定本兵每帧从 m_tByRow 取哪条节拍。
    -- config.rowId 由 addSoldier 阶段从 m_soldierPos[idx].rowId 复制过来；
    -- setSoldierPos 已经按 pos.y 给每个槽位写好（1 = 最前排）。
    -- 异常路径（未走 setSoldierPos / 老 config）默认 rowId=1，行为退化为单节拍。
    soldier.m_rowId = config.rowId or 1
    soldier.m_slotIdx = config.idx

    -- 注意：原本这里每个 soldier 创建后立即 traverse + sort + traverse + setSideOffset，
    -- 桶板加 6 个会跑 6 次 O(N log N)；现在批量统一在 addSoldier 末尾 _refreshSoldierSideOffset
    -- 跑 1 次。这意味着循环创建期间 soldier.m_sideOffset 还是默认 (0,0)，
    -- 但循环没结束前没人会调 soldier:move（move 由 touch 触发），不会读到中间态。

    self:addHpBar(soldier)

    if not self.m_soldierSize then
        -- soldier:getSize() 现在返回的是 soldier.m_sizeCache 引用；这里要长期持有，
        -- 必须 clone 出独立 cc.size，否则后续 soldier 自己若再调 getSize 会写穿。
        local s = soldier:getSize()
        self.m_soldierSize = cc.size(s.width, s.height)
    end

    if showAppearEffect then
        soldier:showAppearEffect()
    end

    return soldier
end

function PaoKuPlayerSystem:addHpBar(target)
    local system = self.m_ctrl:addHpBar(target, 2)
end

-- 一次性按 x 排序 + 把整组的两端位置塞回每个 soldier 的 sideOffset。
-- 抽出来批量调，把原本 createSoldier 内 N 次 traverse + sort + traverse 压成 1 次。
function PaoKuPlayerSystem:_refreshSoldierSideOffset()
    if not self.m_soldierList or self.m_soldierList.size == 0 then
        return
    end
    -- 复用临时数组，避免每次批量加兵都 new
    local array = self.m_sortArray
    if not array then
        array = {}
        self.m_sortArray = array
    end
    for i = #array, 1, -1 do array[i] = nil end
    self.m_soldierList:traverse(function(value)
        array[#array + 1] = value
    end)
    if #array == 0 then return end
    table.sort(array, function(a, b)
        return a:getPosition().x < b:getPosition().x
    end)
    local leftPos = array[1]:getPosition()
    local rightPos = array[#array]:getPosition()
    self.m_soldierList:traverse(function(value)
        value:setSideOffset(leftPos, rightPos)
    end)
end

function PaoKuPlayerSystem:update(dt)
    if not self.m_soldierList then
        return
    end
    local data = self:getBulletData()
    if not data then return end

    -- 主路径：按 row 的独立节拍 m_tByRow[rowId] 触发。
    -- soldier:update 接口不变（拿 mt 当本帧周期 t）；mt 是它所在排的、不是全局的。
    -- 同排所有 soldier 拿到的 mt 完全一样 → 同帧齐射；不同排相位差 = rowFireDelay。
    local R = self.m_rowCount or 0
    if R > 0 and self.m_tByRow and #self.m_tByRow == R then
        local atk = data.attackSpeed
        local tByRow = self.m_tByRow
        for rowId = 1, R do
            tByRow[rowId] = tByRow[rowId] + dt
        end
        self.m_soldierList:traverse(function(value)
            if not value:isState(PaoKuCommon.PlayerState.Live) then
                return
            end
            value:tickBlockSpawnImmunity()
            local rowId = value.m_rowId or 1
            local mt = tByRow[rowId] or 0
            value:update(mt, dt)
        end)
        for rowId = 1, R do
            if tByRow[rowId] >= atk then
                tByRow[rowId] = 0
            end
        end
        return
    end

    -- Fallback：rowFire 未初始化（setSoldierPos 还没跑 / attackSpeed 不可用）→ 退回单节拍，
    -- 与原版语义完全一致，保证异常路径不挂、行为不丢。
    self.m_t = self.m_t + dt
    if self.m_firstFire then
        self.m_t = data.attackSpeed
        self.m_firstFire = false
    end
    self.m_soldierList:traverse(function(value)
        if not value:isState(PaoKuCommon.PlayerState.Live) then
            return
        end
        value:tickBlockSpawnImmunity()
        value:update(self.m_t, dt)
    end)
    if self.m_t >= data.attackSpeed then
        self.m_t = 0
    end
end

function PaoKuPlayerSystem:onTouchBegan( x, y )
    self.m_inMove = false
    if self.m_isOver then
        return false
    end
    local mapConfig = self.m_ctrl:getMapConfig()
    self.m_startPos = cc.p(x, mapConfig.bottom_y)
    self.m_prevPos = cc.p(x, mapConfig.bottom_y)
    self.m_direction = PaoKuCommon.MoveDirection.No
	return true
end

function PaoKuPlayerSystem:onTouchMoved(x, y)
    -- m_prevPos / m_startPos 只在 onTouchBegan 成功时初始化、onTouchEnded 时清空。
    -- 但游戏结束(m_isOver)时本系统的 onTouchBegan 会提前 return 不做初始化，而
    -- PaoKuGameView:onTouchBegan 恒返回 true，后续 moved 仍会进来；多点触控/事件乱序也可能
    -- 在 ended 之后再收到 moved。这些情况下 m_prevPos 为 nil，直接忽略本次移动，避免 index nil 崩溃。
    if self.m_isOver or not self.m_prevPos or not self.m_startPos then
        return
    end
    self.m_inMove = true
    local mapConfig = self.m_ctrl:getMapConfig()
    local curPos = cc.p(x, mapConfig.bottom_y)
    local direction = PaoKuCommon.MoveDirection.No
    if curPos.x > self.m_prevPos.x then
        direction = PaoKuCommon.MoveDirection.right
    elseif curPos.x < self.m_prevPos.x then
        direction = PaoKuCommon.MoveDirection.Left
    end
    if self.m_direction ~= PaoKuCommon.MoveDirection.No and self.m_direction ~= direction then
        self.m_startPos = cc.p(self.m_prevPos.x, self.m_prevPos.y)
        self:setSoldierStartPos()
    end
    local offset = cc.pSub(curPos, self.m_startPos)
    self:setSoldierMove(offset, direction)
    self.m_direction = direction
    self.m_prevPos = curPos
end

function PaoKuPlayerSystem:onTouchEnded( x, y )	
    self.m_inMove = false
    self.m_startPos = nil
    self.m_prevPos = nil
    self.m_direction = PaoKuCommon.MoveDirection.No
    self:setSoldierStartPos()
    self.m_soldierList:traverse(function(value)
        if value:isState(PaoKuCommon.PlayerState.Dead) then
            return
        end
        value:stopMove()
    end)
end

function PaoKuPlayerSystem:setSoldierCenterOffset(offset)
    self.m_soldierCenterPos = cc.pAdd(self.m_soldierCenterPos, offset)
end

function PaoKuPlayerSystem:getSoldierCenterPos()
    return self.m_soldierCenterPos
end

function PaoKuPlayerSystem:getSoldierSize()
    if self.m_soldierSize then
        return self.m_soldierSize
    end
    return cc.size(0, 0)
end

function PaoKuPlayerSystem:setSoldierStartPos()
    self.m_soldierList:traverse(function(value)
        if value:isState(PaoKuCommon.PlayerState.Dead) then
            return
        end
        value:setStartPos(value:getPosition())
    end)
end

function PaoKuPlayerSystem:setSoldierMove(pos, direction)
    local offset = cc.p(0, 0)
    self.m_soldierList:traverse(function(value)
        if value:isState(PaoKuCommon.PlayerState.Live) then
            offset = value:move(pos, direction)
        end
    end)
    self:setSoldierCenterOffset(offset)
end

-- 碰撞

function PaoKuPlayerSystem:getSoldierList()
    return self.m_soldierList
end

function PaoKuPlayerSystem:destoryAllSoldier()
    self.m_isOver = true
    self.m_soldierList:traverse(function(value)
        value:destory()
    end)
    self.m_soldierList:clear()
end

-- 当前还活着（未 Dead）的士兵数
function PaoKuPlayerSystem:getLiveSoldierCount()
    local n = 0
    self.m_soldierList:traverse(function(value)
        if value:isState(PaoKuCommon.PlayerState.Live) then
            n = n + 1
        end
    end)
    return n
end

-- 按生成顺序（m_soldierList head → tail，越早 createSoldier 越靠前）干掉前 num 个还活着的士兵。
-- 调用方需保证 num <= 当前活着的数量；若想"全杀"请直接用 destoryAllSoldier，那条路径还会清空 list / 立刻置 isOver。
-- 这里走的是 beAttacked 同款路径：destory() + recycleSoldier()，等 controller 后续 removeDeadSoldier 统一清理。
-- 返回实际杀掉的数量。
function PaoKuPlayerSystem:destorySoldiersBySpawnOrder(num)
    if not num or num <= 0 then
        return 0
    end
    local toKill = {}
    self.m_soldierList:traverse(function(value)
        if value:isState(PaoKuCommon.PlayerState.Live) then
            table.insert(toKill, value)
            if #toKill >= num then
                return true
            end
        end
    end)
    for _, sol in ipairs(toKill) do
        sol:destory()
        self:recycleSoldier(sol)
    end
    return #toKill
end

-- 移除死亡的士兵

function PaoKuPlayerSystem:recycleSoldier(soldier)
    table.insert(self.m_removeArray, soldier)
end

function PaoKuPlayerSystem:removeDeadSoldier()
    for index, value in pairs(self.m_removeArray) do
        if value.m_listNode then
            self.m_soldierList:removeNode(value.m_listNode)
            value.m_listNode = nil
        else
            self.m_soldierList:removeByValue(value)
        end
        -- 与 enemy 池化等价：摘 list 后归还到 m_soldierCach，下次 createSoldier 直接复用。
        -- 顺手回收 HpBar、隐藏全部节点，避免池里的 soldier 还在屏幕上做 HpBar 更新 / 显示残影。
        self:_recycleSoldierToCach(value)
    end
    self.m_removeArray = {}
end

-- 把已死亡 soldier 全套节点回到池：HpBar 归还 hp 池、所有 cocos 节点设隐藏、
-- 再塞进 m_soldierCach。下次 createSoldier 走池路径直接 reinit 复用。
function PaoKuPlayerSystem:_recycleSoldierToCach(soldier)
    if not soldier then return end
    self:_releaseSoldierSlotIdx(soldier.m_slotIdx)
    soldier.m_slotIdx = nil
    -- HpBar 与 soldier 是 1:1，按 obj 回收（同 enemy 的 PaoKuShield:recycle 路径）
    self.m_ctrl:recycleHpBar(soldier)
    self:_hidePooledSoldier(soldier)
    local cach = self.m_soldierCach
    if cach then
        cach[#cach + 1] = soldier
    end
end

function PaoKuPlayerSystem:onPlayerDead(player)
    local isOver = true
    self.m_soldierList:traverse(function(value)
        if value:isState(PaoKuCommon.PlayerState.Live) then
            isOver = false
            return true
        end
    end)
    if isOver then
        self.m_isOver = true
        self.m_ctrl:showResultView(false)
    end
end

-- 吃子弹

function PaoKuPlayerSystem:setWeaponLevel(level, showAnimation)
    self.m_weaponLevel = level
    if showAnimation then
        self.m_soldierList:traverse(function(value)
            if value:isState(PaoKuCommon.PlayerState.Live) then
                value:upDateInitAnimation(level)
            end
        end)
    end
end

function PaoKuPlayerSystem:getWeaponLevel()
    return self.m_weaponLevel
end

function PaoKuPlayerSystem:setBulletData(data)
    self.m_bulletData = data
    -- attackSpeed 改变 → 重算每排初始相位（升级武器时也会触发，自动对齐新的射击周期）
    self:_initRowFire(data and data.attackSpeed or nil)
end

function PaoKuPlayerSystem:getBulletData()
    return self.m_bulletData
end

function PaoKuPlayerSystem:getAnimationFrames(key)
    if not self.m_frames then
        self.m_frames = {}
    end
    
    if self.m_frames[key] then
        return self.m_frames[key]
    end
    local startIndex = 0
    local endIndex = 50
    if key == "Blue_Lv4@attack" then
        startIndex = 6
        endIndex = 14
    end
    local temp = {}
    for i=startIndex,endIndex do
        local sprName = key.."_"..i..".png"
        local sf = CCLoadSprite:call("getSF", sprName)
        if sf then
            table.insert(temp, sf)
        else
            break
        end
    end
    self.m_frames[key] = temp  
    return temp
end

function PaoKuPlayerSystem:getPlayerPos()
    return self:getSoldierCenterPos()
end

return PaoKuPlayerSystem