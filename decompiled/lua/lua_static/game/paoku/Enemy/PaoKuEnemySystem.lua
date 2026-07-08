local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local DoubleLinkedList = Drequire("game.paoku.CommonUtil.DoubleLinkedList")
local PaoKuEnemySystem = class("PaoKuEnemySystem")

function PaoKuEnemySystem:create(ctrl)
    local com = PaoKuEnemySystem.new()
    com:init(ctrl)
    return com
end

function PaoKuEnemySystem:init(ctrl)
    self.m_ctrl = ctrl
    -- 使用双向链表：tail 插入与已知节点删除均为 O(1)，批量出生 / 大面积击杀时
    -- 从原先的 O(N²) 降为 O(N)
    self.m_enemyList = DoubleLinkedList.new()
    self.m_enemyCachMap = {}
    self.m_id = 1
    -- self.m_cacheSize = 200

    -- 网格单元按所有敌人 collisionSize 的最大值确定，确保 3x3 邻域覆盖所有跨格大怪
    self:_initGridCellSize()

    self.m_enemyMoveList = DoubleLinkedList.new()
    self.m_createIndex = -1

    -- playerX 延迟环形缓存：updateTest 每帧 push 当前 playerX，
    --   读"N 帧前"的值喂给 enemy 追踪，模拟反应延迟。
    --   N = PaoKuCommon.playerXDelayFrames；为 0 时整段被 _getDelayedPlayerX 短路掉。
    self.m_playerXHistory = {}
    self.m_playerXHistoryIdx = 1

    self:updateConfig()

    -- self:schedule()
end

-- 给 addCache 用的"创建期 config"：getEnemyDefaultConfig 每次返回新表，
-- 直接拿来叠 EnemyConfig[1] 字段即可。
-- 不能放 init 里 —— PaoKuGameController.ctor 阶段 m_view 还没赋值，
-- getEnemyDefaultConfig 内部访问 self.m_view:getEnemyLayer() 会 nil。
-- 改成 addCache 第一次跑时（schedule 触发时 view 已就绪）懒构建，整个填充期复用。
function PaoKuEnemySystem:_buildCacheConfig()
    local config = self.m_ctrl:getEnemyDefaultConfig()
    local data = clone(PaoKuCommon.EnemyConfig[1])
    for k, v in pairs(data) do
        config[k] = v
    end
    self.m_cacheConfig = config
end

function PaoKuEnemySystem:_initGridCellSize()
    local maxW, maxH = 0, 0
    for _, c in ipairs(PaoKuCommon.EnemyConfig) do
        if c.collisionSize then
            if c.collisionSize.width > maxW then maxW = c.collisionSize.width end
            if c.collisionSize.height > maxH then maxH = c.collisionSize.height end
        end
    end
    -- 再 +1 避免整除边界落在格上产生歧义；同时避免 maxW/H 为 0
    self.m_cellW = (maxW > 0) and maxW + 1 or 32
    self.m_cellH = (maxH > 0) and maxH + 1 or 32
end

function PaoKuEnemySystem:schedule(totalNum)
    if self.entry then
        return
    end
    self.m_cacheSize = totalNum
    local function update(dt) self:update(dt) end 
	self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(update, 0.02, false)
end

function PaoKuEnemySystem:unSchedule()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
    end
    self.entry = nil
end

function PaoKuEnemySystem:update(dt)
    if not self:addCache() then
        return
    end
    self:unSchedule()
    self.m_ctrl:addEnemyCachOver()
end

function PaoKuEnemySystem:updateConfig()
    for index, value in ipairs(PaoKuCommon.EnemyConfig) do
        local config = self.m_ctrl:getConfigByType(PaoKuCommon.ConfigurationType.Enemy)
        if config and config[index] then
            value.speed = -tonumber(config[index].speed)
            value.hurt = tonumber(config[index].hurt)
            value.atkSpeed = tonumber(config[index].attackSpeed)
            value.hp = tonumber(config[index].hp)
        end
    end
end

function PaoKuEnemySystem:reset()
    local array = {}
    self.m_enemyList:traverse(function(value)
        table.insert(array, value)
    end)
    for index, value in ipairs(array) do
        self:recycleEnemy(value)
    end
    self.m_id = 1
    self.m_gridMap = nil
    -- 行列移动结构整体重建，避免下一局沿用上一局的残留链表 / temp 数据
    self.m_enemyMoveList = DoubleLinkedList.new()
    self.m_addMap = nil
    self.m_addArray = nil
    self.m_createIndex = -1
    -- 清掉上一局残留的 playerX 历史，避免新局头几帧拿到旧值
    self.m_playerXHistory = {}
    self.m_playerXHistoryIdx = 1
end

function PaoKuEnemySystem:addEnemy(config)
    -- 浅拷贝即可：EnemyConfig 模板字段只读，原本 clone 是为防 data.id 写穿全局；
    -- 现在把 id 直接写到 config 上，省一次深拷贝（含嵌套 collisionSize），减少 spawn 时 GC。
    local template = PaoKuCommon.EnemyConfig[config.index]
    for index, value in pairs(template) do
        config[index] = value
    end
    config.id = self.m_id
    self.m_id = self.m_id + 1

    local enemy = nil
    if #self.m_enemyCachMap > 0 then
        enemy = table.remove(self.m_enemyCachMap, #self.m_enemyCachMap)
        enemy:init(config)
        local spriteCom = enemy:getCom("PaoKuEnemySpriteCom")
        spriteCom:init(enemy, config)
        local moveToEndCom = enemy:getCom("PaoKuMoveToEndCom")
        moveToEndCom:init(enemy, config)
        local updateCom = enemy:getCom("PaoKuShieldUpdateCom")
        updateCom:init(enemy, config)
        local moveScaleCom = enemy:getCom("PaoKuMoveScaleCom")
        moveScaleCom:init(enemy, config)
    else
        enemy = self:createEnemy(config)
    end
    enemy:cacheComRefs()
    enemy.m_listNode = self.m_enemyList:insertAtTail(enemy)
    enemy:setStateWithAnimation(PaoKuCommon.EnemyState.appear, true, true)

    self:addHpBar(enemy)
    self:_assignEnemyToGrid(enemy)

    return enemy
end

function PaoKuEnemySystem:addHpBar(target)
    local system = self.m_ctrl:addHpBar(target, 1)
end

function PaoKuEnemySystem:createEnemyWithFormation(param, posData, enemyType, enemyFormation, enemyParam, index, formationIndex)
    if self.m_formation == nil then
        self.m_formation = {}
    end
    if self.m_formation[enemyFormation] == nil then
        local node = Drequire("game.paoku.Enemy.PaoKuEnemyPos"..enemyFormation):create()
        self.m_formation[enemyFormation] = node
    end

    local enemyConfig = PaoKuCommon.isUseLocalConfig and EnemyConfig[enemyType] or self:getEnemyConfigByType(enemyType)
    -- 出生点 y 不一定在 enemyBirthPos.y，按实际 spawn y 现算 enemy scale，避免 startScale
    -- 始终偏小导致 spawn 时 x 间隔不够、enemy 视觉重叠
    local spawnScale = self:_computeScaleAtY(enemyConfig.startScale, enemyConfig.maxScale, posData.pos.y)
    local posArray = self.m_formation[enemyFormation]:getPosArray(enemyConfig, enemyParam, posData.width, spawnScale)

    -- 同一波 createEnemys 内多个 formation(Left/Center/Right)共享同一 m_addMap/m_addArray，
    -- 末尾由 addNewEnemyLine 一次性消费并置 nil。这里除了 index 变化，m_addMap 为 nil(已被上一波消费，
    -- 或首波 index 恰好相等)时也必须重建，避免对 nil 取下标，且不再依赖关卡 JSON 的 index 唯一性。
    if self.m_createIndex ~= index or self.m_addMap == nil then
        self.m_createIndex = index
        self.m_addMap = {}
        self.m_addArray = {}
    end

    local pos = posData.pos
    for i=1,enemyParam.enemyNumber do
        local tempPos = posArray[i]
        if not tempPos then
            break
        end
        tempPos = cc.pAdd(tempPos, pos)
        local newParam = clone(param)
        newParam.startPos = tempPos
        newParam.index = enemyType
        local enemy = self:addEnemy(newParam)
        local isNewLine = false
        if not self.m_addMap[tempPos.y] then
            isNewLine = true
            self.m_addMap[tempPos.y] = {
                data = {
                    moveOver = false,
                    y = tempPos.y,
                    height = 30,
                    -- 关卡 JSON 的 index 字段：同一次 createEnemys 内多排共享同一 spawnIndex。
                    -- y 速度 chain 只在同一 spawnIndex 内生效，避免 Main_16 等关卡里
                    -- 上一波敌人叠摞后 gap<=formationGap 误把新波敌人拉快（比同批木桶快）。
                    spawnIndex = index,
                },
                newIn = DoubleLinkedList.new(),
                inList = DoubleLinkedList.new(),
                tempArray = {},
                groups = DoubleLinkedList.new(),
            }
            table.insert(self.m_addArray, self.m_addMap[tempPos.y])
        end
        local group = self.m_addMap[tempPos.y].tempArray[formationIndex]
        if not group then
            group = {}
            self.m_addMap[tempPos.y].tempArray[formationIndex] = group
        end
        table.insert(group, enemy)
    end
end

function PaoKuEnemySystem:addNewEnemyLine()
    if not self.m_addArray then
        return
    end
    -- 一次性"砖墙错落"：仅在敌人生成时把第 2 排起整排 x 平移一点，让前后排不严格列对齐。
    -- 写到 enemy.m_currentPos.x 上即可，后续移动 / x 追踪 / clamp 都按真实位置工作，
    -- 不会改变后续帧任何 update 逻辑。
    self:_applyRowStaggerToBatch(self.m_addArray)
    for index, value in ipairs(self.m_addArray) do
        for i=1, PaoKuCommon.LevelItemPosType.Size - 1 do
            local value2 = value.tempArray[i]
            if value2 then
                table.sort(value2, function(a, b)
                    return a:getPosition().x < b:getPosition().x
                end)
                local temp = DoubleLinkedList.new()
                for index3, value3 in ipairs(value2) do
                    -- 同时挂到 group / inList，缓存节点以便 O(1) 删除
                    local groupNode = temp:insertAtTail(value3)
                    local inNode = value.inList:insertAtTail(value3)
                    value3.m_rowEntry = value
                    value3.m_rowMembership = "inList"
                    value3.m_rowListNode = inNode
                    value3.m_groupList = temp
                    value3.m_groupNode = groupNode
                    -- 进入行列后切换到 move 动画（出生 appear 已经播完）
                    value3:setStateWithAnimation(PaoKuCommon.EnemyState.move, true, true)
                end
                local ownerNode = value.groups:insertAtTail(temp)
                temp._ownerNode = ownerNode
            end
        end
        value.tempArray = nil
        self.m_enemyMoveList:insertAtTail(value)
    end
    -- m_addMap 与 m_addArray 必须同生命周期一起清空：这批 entry 的 tempArray 上面已被置 nil，
    -- 若只清 m_addArray 而留下 m_addMap，下一波 createEnemys 若 config.index 与本波相同（关卡 JSON
    -- index 重复或缺失），createEnemyWithFormation 的 (m_createIndex ~= index) 判断不成立、不会重建，
    -- 就会复用到 tempArray 已为 nil 的残留 entry → index nil 崩溃。
    self.m_addArray = nil
    self.m_addMap = nil
end

function PaoKuEnemySystem:getEnemyConfigByType(type)
    return PaoKuCommon.EnemyConfig[type]
end

--- 同一波生成的多排敌人在 x 方向做"砖墙错落"：
---   * 按 y 大→小给同波次的排排个 1..N 序（远的当第 1 排基准 dx=0）；
---   * 第 2 排开始按 +offset / -offset 交替平移整排 enemy 的 x；
--- 只动 m_currentPos.x，sprite 节点下一帧 PaoKuEnemySpriteCom:update 用 m_lastPos diff
--- 自然同步；后续移动 / x 追踪 / clamp 完全不需要修改，本函数是"一锤子买卖"。
---
--- 注意时机：调用方是 addNewEnemyLine 开头，enemy 已经 addEnemy（parseParam 写完 m_currentPos）
--- 但还在 tempArray 里、尚未挂入 inList / groups。此刻偏移最干净——不会触发 group 重排，
--- 不会破坏 row 链表，也不会和 _mergeOverlappingGroupsOnXInLine 冲突。
function PaoKuEnemySystem:_applyRowStaggerToBatch(addArray)
    local offset = PaoKuCommon.rowStaggerOffset or 0
    if offset <= 0 or not addArray or #addArray <= 1 then return end
    -- 按 y 大→小排序：远的为第 1 排（基准），近的依次为第 2、3... 排
    local sorted = {}
    for _, v in ipairs(addArray) do sorted[#sorted + 1] = v end
    table.sort(sorted, function(a, b) return a.data.y > b.data.y end)
    -- 第 1 排不偏移；第 2 排起 +d、第 3 排 -d、第 4 排 +d... 砖墙交替
    local lipSize = PaoKuCommon.LevelItemPosType.Size - 1
    for rowIdx = 2, #sorted do
        local dx = ((rowIdx % 2 == 0) and 1 or -1) * offset
        local row = sorted[rowIdx]
        if row.tempArray then
            for i = 1, lipSize do
                local group = row.tempArray[i]
                if group then
                    for _, enemy in ipairs(group) do
                        enemy:setPositionX(enemy:getPositionX() + dx)
                    end
                end
            end
        end
    end
end

function PaoKuEnemySystem:createEnemy(config)
    local enemy = Drequire("game.paoku.Enemy.PaoKuShield"):create(self.m_ctrl, self, config)
    local spriteCom = Drequire("game.paoku.Enemy.PaoKuEnemySpriteCom"):create(enemy, config)
    local moveToEndCom = Drequire("game.paoku.CommonCom.PaoKuMoveToEndCom"):create(enemy, config)
    local updateCom = Drequire("game.paoku.Enemy.PaoKuShieldUpdateCom"):create(enemy, config)
    local moveScaleCom = Drequire("game.paoku.CommonCom.PaoKuMoveScaleCom"):create(enemy, config)
    enemy:cacheComRefs()
    return enemy
end

function PaoKuEnemySystem:addCache()
    if #self.m_enemyCachMap >= self.m_cacheSize then
        return true
    end
    -- 每个 schedule tick 只造一小批，避免单帧集中创建大量 cocos Sprite + addChild 引发 spike。
    -- batch 大小由 PaoKuCommon.cacheCreatePerTick 控制，默认 2 / tick（20ms）。
    if not self.m_cacheConfig then
        self:_buildCacheConfig()
    end
    local config = self.m_cacheConfig
    local batch = PaoKuCommon.cacheCreatePerTick or 2
    local remain = self.m_cacheSize - #self.m_enemyCachMap
    if batch > remain then batch = remain end
    for i = 1, batch do
        local enemy = self:createEnemy(config)
        self:recycleEnemy(enemy)
    end

    return #self.m_enemyCachMap >= self.m_cacheSize
end

-- 根据矩形覆盖的网格单元收集可能相交的敌人（用于子弹/玩家碰撞，避免 O(子弹*敌人数) 全量遍历）
function PaoKuEnemySystem:_getEnemyCandidateSetForRect(rect)
    local gridMap = self.m_gridMap
    if not gridMap then
        return nil
    end
    local mapConfig = self.m_ctrl:getMapConfig()
    local cellW = self.m_cellW
    local cellH = self.m_cellH
    local left = mapConfig.leftPos.x
    local bottom = mapConfig.bottom_y
    local minGx = math.floor((rect.x - left) / cellW)
    local maxGx = math.floor((rect.x + rect.width - left) / cellW)
    local minGy = math.floor((rect.y - bottom) / cellH)
    local maxGy = math.floor((rect.y + rect.height - bottom) / cellH)
    local set = {}
    for gx = minGx, maxGx do
        local col = gridMap[gx]
        if col then
            for gy = minGy, maxGy do
                local cell = col[gy]
                if cell then
                    for i = 1, #cell do
                        set[cell[i]] = true
                    end
                end
            end
        end
    end
    return set
end

local function _unionRect(a, b)
    local minx = math.min(a.x, b.x)
    local miny = math.min(a.y, b.y)
    local maxx = math.max(a.x + a.width, b.x + b.width)
    local maxy = math.max(a.y + a.height, b.y + b.height)
    return cc.rect(minx, miny, maxx - minx, maxy - miny)
end

--- 本帧即将移动后的扫掠 AABB，避免高速子弹穿过薄敌人。
--- 注意 bullet:getRect 现在返回 m_rectCache 同一张表：两次连续调用 r0、r1 是同一个对象，
--- 直接 _unionRect(r0, r1) 会算成「自己 union 自己」。所以这里先把 r0 的 4 个数 snapshot 出来，
--- 拿到 r1 后用基础运算手算 union，避免 cc.rect 分配。
function PaoKuEnemySystem:_getBulletSweepRect(bullet, dt)
    local r0 = bullet:getRect()
    if not dt or dt <= 0 then
        return r0
    end
    local moveCom = bullet.m_moveToEndCom or bullet:getCom("PaoKuBulletMoveToEndCom")
    if not moveCom then
        return r0
    end
    -- snapshot 当前 rect 的 4 个数
    local x0, y0, w0, h0 = r0.x, r0.y, r0.width, r0.height
    local nextPos = moveCom:peekPositionAfterDt(dt)
    -- 这一行会把 m_rectCache 内容覆盖成 nextPos 处的 rect；r0 引用同步失效
    local r1 = bullet:getRect(nextPos)
    -- 复用 m_rectCache 写 union；先在局部算好再写回，避免读到一半被自己覆盖
    local minx = x0 < r1.x and x0 or r1.x
    local miny = y0 < r1.y and y0 or r1.y
    local rx0r1 = r1.x + r1.width
    local ry0r1 = r1.y + r1.height
    local maxx = (x0 + w0) > rx0r1 and (x0 + w0) or rx0r1
    local maxy = (y0 + h0) > ry0r1 and (y0 + h0) or ry0r1
    r1.x = minx
    r1.y = miny
    r1.width = maxx - minx
    r1.height = maxy - miny
    return r1
end

-- 子弹碰撞

function PaoKuEnemySystem:onCollisionBullet(bullet, dt)
    local rect1 = self:_getBulletSweepRect(bullet, dt)
    local isCollide = false
    local candidateSet = self:_getEnemyCandidateSetForRect(rect1)
    local function tryHit(value)
        if value:isState(PaoKuCommon.EnemyState.dead) then
            return
        end
        local rect2 = value:getRect()
        if cc.rectIntersectsRect(rect1, rect2) then
            value:onCollisionBullet(bullet)
            bullet:onCollision()
            isCollide = true
            return true
        end
    end
    -- 空表 {} 在 Lua 中为真：无候选时回退全量遍历，避免漏检
    if candidateSet and next(candidateSet) ~= nil then
        self.m_enemyList:traverse(function(value)
            if candidateSet[value] then
                return tryHit(value)
            end
        end)
    else
        self.m_enemyList:traverse(function(value)
            return tryHit(value)
        end)
    end
    return isCollide
end

function PaoKuEnemySystem:recycleEnemy(enemy)
    -- 行列 / 组 必须先清，避免后续 updateTest 再 setPositionY 到这条已被回收 / 被复用的 enemy
    self:_removeEnemyFromMoveList(enemy)
    self:_removeEnemyFromGridCell(enemy)
    if enemy.m_listNode then
        self.m_enemyList:removeNode(enemy.m_listNode)
        enemy.m_listNode = nil
    else
        -- fallback：理论上不会走到这里，保险
        self.m_enemyList:removeByValue(enemy)
    end
    table.insert(self.m_enemyCachMap, enemy)
    enemy:recycle()
end

--- 把 enemy 从所属行 (inList/newIn) 与所属组中移除；若组随之空了，也从 row.groups 摘掉。
--- 节点都已缓存在 enemy 上，行/组本体清理是 O(1)。
---
--- "中间死人"必须拆组：项目里 group 的语义是「x 方向上紧贴的一组敌人」，中间死一只
---  → groupList 仍是一条链但中间缺一节，主流程会把 head/tail 算作一组，"空位"被当成
---  组内的间距，看上去就是 "整组明明断了还在保持距离"。
--- 正确行为：左半段留在原 group，右半段切出一个新 group 插入 row.groups 原 group 紧后；
--- 之后两组各自走 x 追踪 / _mergeOverlappingGroupsOnXInLine，挨上自然合并、追玩家自然贴脸。
function PaoKuEnemySystem:_removeEnemyFromMoveList(enemy)
    local row = enemy.m_rowEntry
    if row then
        local listNode = enemy.m_rowListNode
        if listNode then
            local list = (enemy.m_rowMembership == "inList") and row.inList or row.newIn
            if list then
                list:removeNode(listNode)
            end
        end
        local groupList = enemy.m_groupList
        local groupNode = enemy.m_groupNode
        if groupList and groupNode then
            -- 在动 groupList:removeNode 之前先取 prev/next，否则节点 prev/next 会被清空，
            -- 拿不到拆组所需的左右两半边界。
            local leftEnd  = groupNode.prev   -- 左半段最后一只
            local rightHead = groupNode.next  -- 右半段第一只
            groupList:removeNode(groupNode)

            if groupList:getSize() == 0 then
                -- 整组没人了，连组节点也摘掉
                if groupList._ownerNode then
                    row.groups:removeNode(groupList._ownerNode)
                    groupList._ownerNode = nil
                end
            elseif leftEnd and rightHead then
                -- 死敌是组中间一只：把右半段（rightHead..原 tail）整段切出，挂成新 group
                -- 接到 row.groups 中原 group 的紧后。链表节点本身全部复用，O(右半段长度)
                -- 仅用于遍历刷新 enemy.m_groupList 反向引用 + 计数。
                self:_splitGroupAtNode(row, groupList, leftEnd, rightHead)
            end
            -- else: 死敌就是原组 head 或 tail，左/右只有一边有内容，groupList:removeNode 之后
            -- 链表自然还是连续的一段，无需拆分。
        end
    end
    enemy.m_rowEntry = nil
    enemy.m_rowMembership = nil
    enemy.m_rowListNode = nil
    enemy.m_groupList = nil
    enemy.m_groupNode = nil
end

--- 把 oldGroup 在 leftEnd / rightHead 之间断开：
---   * leftEnd  : 留在 oldGroup 的最后一个节点（原断点的前驱）
---   * rightHead: 切到新 group 的第一个节点（原断点的后继）
--- oldGroup 保留 head..leftEnd 这一段；新 newGroup 持有 rightHead..原 tail 这一段。
--- 直接接管链表节点，不重建节点；遍历右半段刷新 enemy.m_groupList 反向引用 + size。
--- 新 group 插入 row.groups 中 oldGroup._ownerNode 的紧后（x 上一定排在右边）。
function PaoKuEnemySystem:_splitGroupAtNode(row, oldGroup, leftEnd, rightHead)
    -- 1) 物理断链
    leftEnd.next   = nil
    rightHead.prev = nil

    -- 2) 构造新 group，head/tail 直接接管原右半段
    local newGroup = DoubleLinkedList.new()
    newGroup.head  = rightHead
    newGroup.tail  = oldGroup.tail

    -- 3) 重算两边 size + 改右半段 enemy 的 m_groupList 反向引用
    local rightCount = 0
    local n = rightHead
    while n do
        n.data.m_groupList = newGroup
        rightCount = rightCount + 1
        n = n.next
    end
    newGroup.size = rightCount
    oldGroup.tail = leftEnd
    oldGroup.size = oldGroup.size - rightCount

    -- 4) 挂到 row.groups：插入 oldGroup._ownerNode 的紧后
    if row and row.groups and oldGroup._ownerNode then
        local newOwnerNode = row.groups:insertAfter(oldGroup._ownerNode, newGroup)
        newGroup._ownerNode = newOwnerNode
    else
        -- 兜底（理论不应触发）：直接尾插
        local newOwnerNode = row.groups:insertAtTail(newGroup)
        newGroup._ownerNode = newOwnerNode
    end
end

--- 从空间网格移除（与增量插入成对使用）
function PaoKuEnemySystem:_removeEnemyFromGridCell(enemy)
    local pos = enemy.m_gridPos
    if not pos or not self.m_gridMap then
        enemy.m_gridPos = nil
        return
    end
    local col = self.m_gridMap[pos.x]
    if not col then
        enemy.m_gridPos = nil
        return
    end
    local cell = col[pos.y]
    if cell then
        for i = #cell, 1, -1 do
            if cell[i] == enemy then
                table.remove(cell, i)
                break
            end
        end
    end
    enemy.m_gridPos = nil
end

--- 新加入或重生时写入当前格（避免每帧全量 refresh）
function PaoKuEnemySystem:_assignEnemyToGrid(enemy)
    self:_removeEnemyFromGridCell(enemy)
    if not self.m_gridMap then
        self.m_gridMap = {}
    end
    local pos = enemy:getPosition()
    local x, y = self:getGridPos(enemy, pos)
    if not self.m_gridMap[x] then
        self.m_gridMap[x] = {}
    end
    if not self.m_gridMap[x][y] then
        self.m_gridMap[x][y] = {}
    end
    if not enemy.m_gridPos then
        enemy.m_gridPos = {}
    end
    enemy.m_gridPos.x = x
    enemy.m_gridPos.y = y
    table.insert(self.m_gridMap[x][y], enemy)
end

--- 移动后若跨格则更新网格（O(1) 均摊，替代每帧 refreshSpatialGrid）
function PaoKuEnemySystem:_updateEnemyGridAfterMove(enemy)
    local pos = enemy:getPosition()
    local nx, ny = self:getGridPos(enemy, pos)
    local old = enemy.m_gridPos
    if old and old.x == nx and old.y == ny then
        return
    end
    self:_removeEnemyFromGridCell(enemy)
    if not self.m_gridMap then
        self.m_gridMap = {}
    end
    if not self.m_gridMap[nx] then
        self.m_gridMap[nx] = {}
    end
    if not self.m_gridMap[nx][ny] then
        self.m_gridMap[nx][ny] = {}
    end
    if not enemy.m_gridPos then
        enemy.m_gridPos = {}
    end
    enemy.m_gridPos.x = nx
    enemy.m_gridPos.y = ny
    table.insert(self.m_gridMap[nx][ny], enemy)
end

--- 全量重建（仅用于兼容或调试；正常运行依赖增量接口）
function PaoKuEnemySystem:refreshSpatialGrid()
    self.m_gridMap = {}
    self.m_enemyList:traverse(function(value)
        value.m_gridPos = nil
        self:_assignEnemyToGrid(value)
    end)
end

-- 敌人逻辑
-- 移动 / 碰撞由 updateTest 驱动：
--   * y 方向：后一排逐帧下移，与前一排叠摞；前一排留有空档时，后一排敌人「插入」前一排
--   * 同排相邻敌人组成一组（DoubleLinkedList），组内有序
--   * 组与组之间在 x 轴上追踪 self.m_ctrl:getPlayerCenter()，碰到合成一组
-- updateMove 只是入口，按帧顺序：
--   1) 推进行列移动 / 组追踪 / 合并 / 插入
--   2) 每个敌人刷新精灵 / 缩放 / 状态机
function PaoKuEnemySystem:updateMove(dt)
    self.m_attackTarget = self.m_lastAttackTarget
    self.m_lastAttackTarget = nil

    self:updateTest(dt)
    -- 攻击放在 updateTest 之后：updateTest 已经把本帧 x 平移量 stamp 到 group._lastStepX，
    -- 攻击逻辑用它判断「正在追踪玩家 → 暂停攻击」，从而体现移动优先于攻击。
    self:_updateAttack(dt)

    self.m_enemyList:traverse(function(value)
        if value:isState(PaoKuCommon.EnemyState.dead) then
            return
        end
        local com = value.m_shieldUpdateCom or value:getCom("PaoKuShieldUpdateCom")
        if com then
            com:update(dt)
        end
        -- 网格仍然按敌人位置增量维护，子弹碰撞会读它
        self:_updateEnemyGridAfterMove(value)
    end)
end

--- 敌人攻击：只有真正落地的「前排」敌人才会触发；
--- 若该组本帧还在 x 追踪玩家（_lastStepX ~= 0），整组让位给移动，先回到 move 动画，不攻击。
function PaoKuEnemySystem:_updateAttack(dt)
    local headNode = self.m_enemyMoveList.head
    if not headNode then
        return
    end
    local v = headNode.data
    -- 前排（node.prev == nil）且整排已落地才允许攻击
    if not v or not v.data or not v.data.moveOver then
        return
    end
    v.groups:traverseForward(function(group)
        if group:getSize() == 0 then
            return
        end
        if group._lastStepX and group._lastStepX ~= 0 then
            -- 整组在移动 → 全部回到 move 动画，攻击挂起
            group:traverseForward(function(enemy)
                if enemy:isState(PaoKuCommon.EnemyState.attack) then
                    enemy:setStateWithAnimation(PaoKuCommon.EnemyState.move, true, true)
                end
            end)
            return
        end
        group:traverseForward(function(enemy)
            self:_tryEnemyAttack(enemy, dt)
        end)
    end)
end

function PaoKuEnemySystem:_tryEnemyAttack(enemy, dt)
    if enemy:isState(PaoKuCommon.EnemyState.dead) or enemy:isState(PaoKuCommon.EnemyState.appear) then
        return
    end
    local target = self:_findAttackTarget(enemy)
    if not target then
        if enemy:isState(PaoKuCommon.EnemyState.attack) then
            enemy:setStateWithAnimation(PaoKuCommon.EnemyState.move, true, true)
        end
        return
    end
    if not enemy:isState(PaoKuCommon.EnemyState.attack) then
        -- 切到 attack 状态本身会把 m_t 清零；本帧不出手，下一帧累计满 atkSpeed 才打第一下
        enemy:setStateWithAnimation(PaoKuCommon.EnemyState.attack, true)
        return
    end
    enemy.m_t = (enemy.m_t or 0) + dt
    local atkSpeed = enemy.m_atkSpeed or enemy:getConfigType("atkSpeed") or 1
    if enemy.m_t >= atkSpeed then
        enemy.m_t = enemy.m_t - atkSpeed
        target:beAttacked(enemy)
    end
end

--- 找最近的可攻击士兵：必须 enemy.y <= soldier.y + soldier.size.height
--- 且 |dx| <= 敌人 collision 半宽 + 士兵半宽
function PaoKuEnemySystem:_findAttackTarget(enemy)
    local pos = enemy:getPosition()
    local cSize = enemy.m_collisionSize or enemy:getConfigType("collisionSize")
    local enemyHalfW = (cSize and cSize.width or 0) * 0.5
    local list = self.m_ctrl:getSoldierList()
    if not list then
        return nil
    end
    local result = nil
    local resultDx = math.huge
    list:traverse(function(soldier)
        if soldier:isState(PaoKuCommon.PlayerState.Dead) then
            return
        end
        local sp = soldier:getPosition()
        local size = soldier:getSize()
        if pos.y > sp.y + size.height then
            return
        end
        local halfSoldierW = size.width * 0.5
        local dx = pos.x - sp.x
        local absDx = dx >= 0 and dx or -dx
        if absDx <= enemyHalfW + halfSoldierW and absDx < resultDx then
            resultDx = absDx
            result = soldier
        end
    end)
    return result
end

function PaoKuEnemySystem:onEnemyDead(enemy)
    self.m_ctrl:updateProgress(1)
end

-- 辅助方法

function PaoKuEnemySystem:getEnemyList()
    return self.m_enemyList
end

function PaoKuEnemySystem:getAnimationFrames(key)
    if not self.m_frames then
        self.m_frames = {}
    end
    if self.m_frames[key] then
        return self.m_frames[key]
    end
    local temp = {}
    for i=0,50 do
        local sprName = key.."_"..i..".png"
        --local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        local sf = CCLoadSprite:call("getSF", sprName)
        if sf then
            table.insert(temp, sf)
        end
    end
    self.m_frames[key] = temp  
    return temp
end

function PaoKuEnemySystem:setAttackTarget(id)
    if not self.m_lastAttackTarget then
        self.m_lastAttackTarget = {}
    end
    self.m_lastAttackTarget[id] = true
end

function PaoKuEnemySystem:isTargetAttack(id)
    if self.m_attackTarget and self.m_attackTarget[id] then
        return true
    end
    return false
end

function PaoKuEnemySystem:getGridPos(enemy, pos)
    local mapConfig = self.m_ctrl:getMapConfig()
    local x = math.floor((pos.x - mapConfig.leftPos.x) / self.m_cellW)
    local y = math.floor((pos.y - mapConfig.bottom_y) / self.m_cellH)
    return x, y
end

function PaoKuEnemySystem:getGridMap()
    return self.m_gridMap
end

--- 「伪透视」速度系数：dy/dt = speedY * factor，沿 y 进度 t 走缓动曲线。
--- 标度故意用 mapConfig.enemyBirthPos.y → mapConfig.enemyMinY（写死值），
--- 与 PaoKuMoveScaleCom 算 scale 用的同一套基准，避免动态 enemyMinY 抖动时速度跟着抖。
--- factor = ySpeedFactorMin + ease(t) * (ySpeedFactorMax - ySpeedFactorMin)
--- ease 由 PaoKuCommon.yProgressEase 决定，默认 easeInSine（先慢后快）。
function PaoKuEnemySystem:_getYSpeedFactor(y)
    local ease = PaoKuCommon.yProgressEase
    local fMin = PaoKuCommon.ySpeedFactorMin or 1
    local fMax = PaoKuCommon.ySpeedFactorMax or fMin
    if not ease then
        return fMax
    end
    local mapConfig = self.m_ctrl:getMapConfig()
    local birthY = mapConfig.enemyBirthPos.y
    local minY = mapConfig.enemyMinY
    local total = birthY - minY
    if total <= 0 then
        return fMax
    end
    local t = (birthY - y) / total
    if t < 0 then t = 0 end
    if t > 1 then t = 1 end
    return fMin + ease(t) * (fMax - fMin)
end

--- playerX 反应延迟：把当前帧 playerX 推入环形缓存，返回 N 帧前的 playerX。
---   N = PaoKuCommon.playerXDelayFrames。N <= 0 → 短路直接返回当前值。
---   缓存大小固定为 N；首次填充时全部预热为 currentX，避免前 N 帧拿到 nil。
---   N 变更（如热更）会触发重新预热为当前值。
function PaoKuEnemySystem:_getDelayedPlayerX(currentX)
    local N = PaoKuCommon.playerXDelayFrames or 0
    if N <= 0 then return currentX end

    local hist = self.m_playerXHistory
    if #hist ~= N then
        -- 首次 / N 变化：重置并用 currentX 预热整个缓冲
        for i = 1, N do hist[i] = currentX end
        for i = #hist, N + 1, -1 do hist[i] = nil end
        self.m_playerXHistoryIdx = 1
    end

    local idx = self.m_playerXHistoryIdx
    local delayed = hist[idx]
    hist[idx] = currentX
    self.m_playerXHistoryIdx = (idx % N) + 1
    return delayed
end

--- 与 PaoKuMoveScaleCom:update 共用同一套公式，给定 startScale / maxScale 和 y，
--- 现算 enemy 在该 y 处的显示 scale；用于 spawn 时按真实 spawn y 计算正确 x 间隔
--- （PaoKuLevelCtrl:getStartPos 的 posY 可让 spawn y 落在 (bottom_y, birthY) 之间，
---  此时实际 scale > startScale，不能按 startScale 排间隔）。
function PaoKuEnemySystem:_computeScaleAtY(startScale, maxScale, y)
    if not startScale then return 1 end
    maxScale = maxScale or startScale
    local mapConfig = self.m_ctrl:getMapConfig()
    local birthY = mapConfig.enemyBirthPos.y
    local minY = mapConfig.enemyMinY
    local total = birthY - minY
    if not total or total <= 0 then return startScale end
    local t = (birthY - y) / total
    if t < 0 then t = 0 elseif t > 1 then t = 1 end
    local ease = PaoKuCommon.yProgressEase or PaoKuCommon.easeLinear
    return startScale + ease(t) * (maxScale - startScale)
end

--- 一次遍历活士兵，同时算出本帧敌人追踪用到的两个量：
---   1) enemyMinY：敌人 y 推进的终点 = 前排活士兵 y(max) + endOffsetY
---      前排全部阵亡时 max y 自动落到次前排，敌人重新下落到新的 enemyMinY。
---   2) playerX  ：x 追踪目标 = 前排（与 max y 同一排）活士兵中、
---      x 距离 self.m_ctrl:getPlayerCenter() 最近的那个士兵的 x。
--- 完全没有活士兵时回退到 mapConfig.enemyMinY / getPlayerCenter()（兜底，
--- 此时多半已经触发结算）。
function PaoKuEnemySystem:_getEnemyTrackInfo()
    local centerX = self.m_ctrl:getPlayerCenter()
    local list = self.m_ctrl:getSoldierList()
    if not list then
        return self.m_ctrl:getMapConfig().enemyMinY, centerX
    end
    -- 第一遍：取前排 y(max)
    local frontY
    list:traverse(function(soldier)
        if soldier:isState(PaoKuCommon.PlayerState.Dead) then
            return
        end
        local sy = soldier:getPosition().y
        if not frontY or sy > frontY then
            frontY = sy
        end
    end)
    if not frontY then
        return self.m_ctrl:getMapConfig().enemyMinY, centerX
    end
    -- 第二遍：在前排里找 x 距 centerX 最近的活士兵
    local nearestX, nearestAbs
    list:traverse(function(soldier)
        if soldier:isState(PaoKuCommon.PlayerState.Dead) then
            return
        end
        local pos = soldier:getPosition()
        -- 同一排：y 接近 frontY（容忍浮点误差）
        if math.abs(pos.y - frontY) > 0.5 then
            return
        end
        local d = pos.x - centerX
        local a = d >= 0 and d or -d
        if not nearestAbs or a < nearestAbs then
            nearestAbs = a
            nearestX = pos.x
        end
    end)
    return frontY + PaoKuCommon.endOffsetY, nearestX or centerX
end

--- 主循环：y 叠摞 + 后→前插入 + x 轴追踪玩家 + 同排组合并
function PaoKuEnemySystem:updateTest(dt)
    -- enemyMinY ：按「玩家最前一排活士兵 y + endOffsetY」每帧算，前排被打光会自动下移；
    -- playerX   ：前排活士兵里 x 距 getPlayerCenter() 最近的那个士兵的 x，作为本帧 x 追踪目标
    local enemyMinY, playerX = self:_getEnemyTrackInfo()
    -- 反应延迟：用 N 帧前的 playerX 当本帧追踪目标（N = PaoKuCommon.playerXDelayFrames）
    playerX = self:_getDelayedPlayerX(playerX)
    local speed = PaoKuCommon.speedY
    local speedX = PaoKuCommon.speedX
    -- 多落 0.5 像素的容忍，避免浮点 == 反复触发 false→true 状态抖动
    local _restEps = 0.5
    -- 编队 lock-step：沿 head → tail 链式传递「上一排实际用的 factor」，
    -- 后排取 max(own, prevUsed)，即「后排不能比前排慢」。
    -- 这样前排越快、后排被拉到一样快，相邻两排的 y 差只会保持或缩小，绝不放大。
    -- head 没有 prev，按自己 own factor 跑；后续每排把"实际用的 factor"链下去。
    local prevUsedFactor
    self.m_enemyMoveList:traverseForwardWithNode(function(node, v)
        -- 每轮都用 node.prev 现场判断；上一轮如果 removeNode(node) 删掉了前排，
        -- 这一轮的「新头」就会自动变成 first，不会再 node.prev.data 崩。
        local fornt = node.prev and node.prev.data or nil

        -- 关键修正：前排被打光（fornt == nil 或 fornt 还在下落 / 已让位）时，
        -- 后排原本贴在「旧前排顶」上的 moveOver = true 必须撤销，否则会卡在原高度。
        -- 期望叠放线：没有前排时是 enemyMinY；有前排且前排已落地时是 fornt.y + fornt.height；
        -- 前排还没落地则没有「贴叠」的概念，统一回滚 moveOver。
        if v.data.moveOver then
            local restY
            if not fornt then
                restY = enemyMinY
            elseif fornt.data.moveOver then
                restY = fornt.data.y + fornt.data.height
            end
            if not restY or v.data.y > restY + _restEps then
                v.data.moveOver = false
            end
        end

        -- 本排「想用」的 factor：先按自己 y 算 own；
        -- 再判定本排与前排是不是「同编队」：
        --   gap = v.data.y - (fornt.data.y + fornt.data.height) <= formationGap
        --   且 spawnIndex 相同（同一关卡波次）才算同编队
        --   同编队则 chain max(prevUsed, own)，后排不能比前排慢；
        --   不同 spawnIndex 即使 gap 很小也不 chain —— 否则上一波叠摞后的 y 间距
        --   会让新波敌人继承 prevUsedFactor（前面波次已走近的高 factor），
        --   比同批生成的木桶/方块（MoveToEndCom 各自算 factor）明显更快。
        -- moveOver 的排也要把本排 factor 传下去，否则被 head 卡住后链就断了。
        local ownFactor = self:_getYSpeedFactor(v.data.y)
        local rowFactor = ownFactor
        local inFormation = false
        if fornt then
            local gap = v.data.y - (fornt.data.y + fornt.data.height)
            if gap <= PaoKuCommon.formationGap
                and fornt.data.spawnIndex == v.data.spawnIndex then
                inFormation = true
            end
        end
        if inFormation and prevUsedFactor and prevUsedFactor > rowFactor then
            rowFactor = prevUsedFactor
        end
        prevUsedFactor = rowFactor

        if v.data.moveOver then
            if fornt then
                -- 整排已落地的后排：尝试把没有 x 重叠的敌人「插队」到前排
                self:_tryInsertBackRowIntoFront(v, fornt)
            end
            -- 否则就是前排本身已落地：本帧不做 y 推进；x 追踪在第二段统一处理
        else
            local y = v.data.y + speed * rowFactor * dt
            if not fornt then
                if enemyMinY >= y then
                    y = enemyMinY
                    v.data.moveOver = true
                end
            else
                if fornt.data.moveOver and y <= fornt.data.y + fornt.data.height then
                    v.data.moveOver = true
                end
                if v.data.moveOver then
                    y = fornt.data.y + fornt.data.height
                end
            end
            v.data.y = y
            v.inList:traverseForward(function(enemy)
                enemy:setPositionY(y)
            end)
        end

        -- newIn：被插入到前排的敌人，继续按自身 y 下移到本排基准线后并入 inList
        --       用本排的 rowFactor，与 inList 同步，避免 newIn 内部又被拉开
        v.newIn:traverseForwardWithNode(function(nNode, enemy)
            local y = enemy:getPositionY()
            y = y + speed * rowFactor * dt
            if y <= v.data.y then
                y = v.data.y
                v.newIn:removeNode(nNode)
                local inNode = v.inList:insertAtTail(enemy)
                enemy.m_rowMembership = "inList"
                enemy.m_rowListNode = inNode
            end
            enemy:setPositionY(y)
        end)

        if v.inList:getSize() == 0 and v.newIn:getSize() == 0 then
            self.m_enemyMoveList:removeNode(node)
        end
    end)

    -- 紧贴排布（y 已推进、x 还未追踪）：按每只 enemy 当前 scale * collisionSize.width 重排每组 x，
    --   组中心不变，相邻 enemy 紧贴无缝。详见 _repositionGroupByScale 注释。
    do
        local mapConfigForRepos = self.m_ctrl:getMapConfig()
        local easeForRepos = PaoKuCommon.yProgressEase or PaoKuCommon.easeLinear
        self.m_enemyMoveList:traverseForward(function(v)
            v.groups:traverseForward(function(g)
                self:_repositionGroupByScale(g, mapConfigForRepos, easeForRepos)
            end)
        end)
    end

    -- playerX 已在函数开头从 _getEnemyTrackInfo() 拿到（= 前排里 x 离 getPlayerCenter() 最近的士兵 x）
    -- maxStepX 改为「按本排自己的 y 算 factor」每排单独算；y 越靠近目标，x 步长越大。
    --   故意用 ownFactor（v.data.y 直接算）而不是 y 推进的 chained rowFactor：
    --   x 追踪没有「相邻排不能拉开」的约束，按视觉远近来定步长更符合"近处反应快、远处反应慢"的直觉。
    -- 整排锁定阈值 xTrackDead：仅对「到达玩家前的第一排（m_enemyMoveList.head 且 moveOver）」生效；
    --   本排所有组与 playerX 的 max|dx| <= xTrackDead → 整排 stepX=0、攻击优先；
    --   超出阈值则整排恢复 x 追踪，避免「玩家在动但一部分组先停下」造成的组间撕裂 / 攻击抖动。
    -- 其余情况（rear 行、前排还没落地）：每组按自己 dx 直接平移，不锁，跟随 playerX。
    -- 出生缓冲：每排从 enemyBirthPos.y 起算，下降距离 < collisionStartDistance 之前
    --          只做 y 推进，不参与 x 追踪 / 锁定 / 攻击判定，模拟 PaoKuMoveToEndCom 的入场段。
    -- 编队同步：跟 y 速度 chain 用同一套 formationGap 规则 ——
    --          若本排与前排同编队（gap <= formationGap）且前排已经 ready，本排也立即 ready，
    --          避免一波中前排已开始追玩家、后排还在直直下落的撕裂感；
    --          新一波（gap > formationGap）则各自等自己下降满 collisionStartDistance。
    local mapConfig = self.m_ctrl:getMapConfig()
    local birthY = mapConfig.enemyBirthPos.y
    local collisionStartDistance = mapConfig.collisionStartDistance or 0
    local xTrackDead = PaoKuCommon.xTrackDead
    -- 临时数组：本帧迭代用，复用对象，避免每排都 new
    local _groupDxArr = {}
    local prevXTrackReady = false
    self.m_enemyMoveList:traverseForwardWithNode(function(node, v)
        local fornt = node.prev and node.prev.data or nil

        -- 本排自己是否已下降满 collisionStartDistance
        local ownReady = (collisionStartDistance <= 0) or ((birthY - v.data.y) >= collisionStartDistance)
        -- 链式传播：本排不 own ready 时，看是否与前排同编队、且前排 ready，是则跟随 ready
        local xTrackReady = ownReady
        if not xTrackReady and fornt and prevXTrackReady then
            local gap = v.data.y - (fornt.data.y + fornt.data.height)
            if gap <= PaoKuCommon.formationGap
                and fornt.data.spawnIndex == v.data.spawnIndex then
                xTrackReady = true
            end
        end
        prevXTrackReady = xTrackReady

        if not xTrackReady then

            -- 缓冲段：y 由第一段照旧推进；x 不追 playerX，改为 PaoKuMoveToEndCom 的方式：
            --   按 enemy 自身 m_rotation（出生时按 startPos.x 相对 centerX 算好）算 vx，
            --     rotation > 0  → vx = -sin(rot)   (向左漂)
            --     rotation <= 0 → vx =  sin(|rot|) (向右漂)
            --   dx = vx * |enemySpeed| * factor * dt （factor 与 y 同一套伪透视，远小近大）
            --   等价 PaoKuMoveToEndCom:update 单帧增量，但 y 仍由 updateTest 第一段统一推。
            local bufFactor = self:_getYSpeedFactor(v.data.y)
            local function applyBufferMoveX(e)
                if not e then return end
                local rot = e.m_rotation or 0
                if rot == 0 then return end
                local vx
                if rot > 0 then
                    vx = -math.sin(rot * math.pi / 180)
                else
                    vx = math.sin(-rot * math.pi / 180)
                end
                local sp = e:getConfigType("speed") or speed
                local dx = vx * math.abs(sp) * bufFactor * dt
                if dx ~= 0 then
                    e:setPositionX(e:getPositionX() + dx)
                end
            end
            v.inList:traverseForward(applyBufferMoveX)
            v.newIn:traverseForward(applyBufferMoveX)

            -- 缓冲段：跳过 x 追踪 / 锁定 / 攻击判定，所有组 _lastStepX 置 0 保持干净
            v.groups:traverseForward(function(list)
                list._lastStepX = 0
            end)
            return
        end

        -- 是否「真正到玩家前第一排」：head 节点（node.prev == nil）且本排已 moveOver 落地
        local isFront = (node.prev == nil) and v.data.moveOver

        -- 本排 x 步长上限：与 y 同一套伪透视 factor（远小近大），按本排自己 y 算
        local xFactor = self:_getYSpeedFactor(v.data.y)
        local maxStepX = speedX * xFactor * dt

        -- 特殊模式：本排已 moveOver、x 方向已合并为单组、且前排存在 ——
        --   若本排（单组）整体比前排（所有组并集）宽，则放弃 playerX 追踪，
        --   改为「往两侧溢出更多的那一侧」推 ——
        --     leftOverflow  = frontLeft  - vLeft   (>0 表本排在左侧探出前排)
        --     rightOverflow = vRight     - frontRight
        --   哪侧 overflow 更大就往哪侧 maxStepX 平推；相等则本帧不动。
        --   达成后续效果：随帧推动，本排会沿溢出方向滑出前排，让 _tryInsertBackRowIntoFront
        --   有机会把本排敌人作为新的端 group 接到前排两侧，缓解 y 堆积。
        if v.data.moveOver and v.groups:getSize() == 1 and fornt and fornt.groups:getSize() > 0 then
            local vGroup = v.groups:getHead()
            local vLeft, vRight = self:_groupCollisionXBounds(vGroup)
            if vLeft and vRight then
                local frontLeft, frontRight = math.huge, -math.huge
                fornt.groups:traverseForward(function(g)
                    local l, r = self:_groupCollisionXBounds(g)
                    if l and (l < frontLeft) then frontLeft = l end
                    if r and (r > frontRight) then frontRight = r end
                end)
                if frontLeft < math.huge and (vRight - vLeft) > (frontRight - frontLeft) then
                    local leftOver  = frontLeft - vLeft
                    local rightOver = vRight - frontRight
                    local dir = 0
                    if leftOver > rightOver then dir = -1
                    elseif rightOver > leftOver then dir = 1 end
                    local stepX = dir * maxStepX
                    if stepX ~= 0 then
                        vGroup:traverseForward(function(enemy)
                            enemy:setPositionX(enemy:getPositionX() + stepX)
                        end)
                    end
                    vGroup._lastStepX = stepX
                    return  -- 跳过下方 playerX 追踪 / 锁定逻辑；本排只剩单组也无需合并
                end
            end
        end

        -- 取本排 sidePos：用来把 playerX clamp 到「组实际能追到的最远 x」。
        -- 玩家若被推到屏幕极边（playerX = sideRight）而组也已经顶到 sideRight - halfW，
        -- 原本 dx = playerX - center ≈ halfW（几十像素），stepX 非 0、_lastStepX 非 0，
        -- 但 _clampGroupToSideBounds 又把组拉回原位 ——「想动但没动」让 _updateAttack 永远
        -- 判定为"还在移动"，攻击切不进；xTrackDead 也因为 dx 始终 ≈ halfW 而锁不上。
        -- 改成把 playerX 限到 [sideLeft + halfW, sideRight - halfW] 的"可达区间"算 dx，
        -- 顶到边时 dx 自然衰减到 0，stepX = 0、_lastStepX = 0，攻击 / 锁定 / 追踪都能恢复。
        local rowSidePos   = self.m_ctrl:getSidePos(v.data.y)
        local rowSideLeft  = rowSidePos and rowSidePos.leftPos  and rowSidePos.leftPos.x - 50
        local rowSideRight = rowSidePos and rowSidePos.rightPos and rowSidePos.rightPos.x + 50

        -- 第一遍：扫出每组的 dx 与本排最大 |dx|（front 行用 maxAbs 判锁；rear 行只用每组 dx）
        for i = #_groupDxArr, 1, -1 do _groupDxArr[i] = nil end
        local maxAbs = 0
        v.groups:traverseForward(function(list)
            if list:getSize() == 0 then
                list._lastStepX = 0
                return
            end
            local headD = list:getHead()
            local tailD = list:getTail()
            if not headD or not tailD then
                list._lastStepX = 0
                return
            end
            local rl = headD:getCollisionRect()
            local rr = tailD:getCollisionRect()
            local groupLeft  = rl.x
            local groupRight = rr.x + rr.width
            local center = (groupLeft + groupRight) * 0.5
            local halfW  = (groupRight - groupLeft) * 0.5
            -- 方案 B 核心：clamp playerX 到本组的可达区间
            local effectivePlayerX = playerX
            if rowSideLeft and rowSideRight then
                local lo = rowSideLeft  + halfW
                local hi = rowSideRight - halfW
                if lo > hi then
                    -- 组比 sideBound 还宽（罕见）：fallback 让目标 = 可达中心，
                    -- 避免 lo/hi 反序导致 clamp 把 effective 拉到不一致的端点反复跳。
                    effectivePlayerX = (rowSideLeft + rowSideRight) * 0.5
                else
                    if effectivePlayerX < lo then effectivePlayerX = lo end
                    if effectivePlayerX > hi then effectivePlayerX = hi end
                end
            end
            local dx = effectivePlayerX - center
            local absDx = dx >= 0 and dx or -dx
            if absDx > maxAbs then maxAbs = absDx end
            table.insert(_groupDxArr, { list = list, dx = dx })
        end)

        if isFront and maxAbs <= xTrackDead then
            -- 「真正到达前排」且整排都已对准玩家 → 锁定，攻击优先
            for i = 1, #_groupDxArr do
                _groupDxArr[i].list._lastStepX = 0
            end
        else
            -- rear 行 或 前排还没对准：每组按自己的 dx 平移
            --（步长夹在 [-maxStepX, maxStepX] 且一步不超过剩余 dx，防超调）
            for i = 1, #_groupDxArr do
                local item = _groupDxArr[i]
                local stepX = math.max(-maxStepX, math.min(maxStepX, item.dx))
                if stepX ~= 0 then
                    item.list:traverseForward(function(enemy)
                        enemy:setPositionX(enemy:getPositionX() + stepX)
                    end)
                end
                item.list._lastStepX = stepX
            end
        end
        self:_mergeOverlappingGroupsOnXInLine(v)
    end)

    -- 兜底：每组整体平移到 getSidePos(v.data.y) 的 [leftPos.x, rightPos.x] 内 ——
    --   单次 clamp 覆盖前面所有 x 变更路径（透视重排、追踪、特殊宽于前排模式、_tryInsertBackRowIntoFront 等）；
    --   保留组内相对间距（只整体平移）；组比可用范围更宽时按中心居中两端均匀探出。
    self.m_enemyMoveList:traverseForward(function(v)
        v.groups:traverseForward(function(g)
            self:_clampGroupToSideBounds(g, v.data.y)
        end)
    end)
end

--- 把组整体在 x 方向平移，确保组内最左 / 最右 enemy 的 anchor x 落在
--- getSidePos(refY) 给出的 [leftPos.x, rightPos.x] 内：
---   * 仅整组平移（保留组内 spacing / head-tail 顺序）；
---   * 一侧超出 → 推回该侧；两侧都超出（组宽于可用范围）→ 居中、两端各探出；
---   * refY 默认用 group 头 enemy 的 y；调用方一般传 v.data.y 让同排同 bound。
function PaoKuEnemySystem:_clampGroupToSideBounds(group, refY)
    if not group or group:getSize() == 0 then return end
    local head = group:getHead()
    local tail = group:getTail()
    if not head or not tail then return end

    local minX = head:getPositionX()
    local maxX = tail:getPositionX()

    local y = refY or head:getPositionY()
    local sidePos = self.m_ctrl:getSidePos(y)
    if not sidePos or not sidePos.leftPos or not sidePos.rightPos then return end
    local sideLeft = sidePos.leftPos.x
    local sideRight = sidePos.rightPos.x
    if sideLeft > sideRight then return end

    local shift = 0
    if minX < sideLeft and maxX > sideRight then
        local groupCenter = (minX + maxX) * 0.5
        local sideCenter  = (sideLeft + sideRight) * 0.5
        shift = sideCenter - groupCenter
    elseif minX < sideLeft then
        shift = sideLeft - minX
    elseif maxX > sideRight then
        shift = sideRight - maxX
    end

    if shift ~= 0 then
        group:traverseForward(function(e)
            e:setPositionX(e:getPositionX() + shift)
        end)
    end
end

--- 把后排 v 里没有 x 碰撞的敌人「插队」到前排 fornt：
---   * 与某个前排组左右 5px 内贴边 → 加入该组的 head/tail
---   * 否则在 fornt.groups 中按位置新建一个组
--- 转入的敌人会被同时挂到 fornt.newIn，等待按 y 下落到 fornt.data.y 再并入 inList。
--- 入参 v / fornt 都是 m_enemyMoveList 中的 row 项（v 是当前后排，fornt 是前排）。
function PaoKuEnemySystem:_tryInsertBackRowIntoFront(v, fornt)
    if not fornt or fornt.groups:getSize() == 0 then
        return
    end
    local array = {}
    fornt.groups:traverseForward(function(list)
        if list:getSize() > 0 then
            table.insert(array, {
                left = list:getHead():getCollisionRect().x,
                right = list:getTail():getCollisionRect().x + list:getTail():getCollisionRect().width,
                list = list,
            })
        end
    end)
    v.inList:traverseForwardWithNode(function(node, enemy)
        local isCollide = false
        local insertData = {}
        local rect = enemy:getCollisionRect()
        local insertIndex = 1
        for index, value in ipairs(array) do
            local right = rect.x + rect.width
            if not (right <= value.left or rect.x >= value.right) then
                isCollide = true
            end
            if rect.x >= value.right then
                insertIndex = index
            end
            if isCollide then
                break
            end
            if math.abs(rect.x - value.right) <= 5 then
                insertData.group = value.list
                insertData.side = "righ"
                insertData.offsetX = value.right - rect.x
                insertData.value = value
            elseif math.abs(value.left - right) <= 5 then
                insertData.group = value.list
                insertData.side = "left"
                insertData.offsetX = value.left - right
                insertData.value = value
            end
        end
        if isCollide then
            return
        end

        -- 从原后排 inList + 原 group 摘出（节点已知，O(1)）
        v.inList:removeNode(node)
        local oldGroupList = enemy.m_groupList
        local oldGroupNode = enemy.m_groupNode
        if oldGroupList and oldGroupNode then
            oldGroupList:removeNode(oldGroupNode)
            if oldGroupList:getSize() == 0 and oldGroupList._ownerNode then
                v.groups:removeNode(oldGroupList._ownerNode)
                oldGroupList._ownerNode = nil
            end
        end

        local newGroupList
        local newGroupNode
        if insertData.group then
            if insertData.side == "righ" then
                newGroupNode = insertData.group:insertAtTail(enemy)
                insertData.value.right = insertData.value.right + rect.width
            else
                newGroupNode = insertData.group:insertAtHead(enemy)
                insertData.value.left = insertData.value.left - rect.width
            end
            enemy:setPositionX(enemy:getPositionX() + insertData.offsetX)
            newGroupList = insertData.group
        else
            local temp = DoubleLinkedList.new()
            newGroupNode = temp:insertAtTail(enemy)
            local insertValue = {
                left = rect.x,
                right = rect.x + rect.width,
                list = temp,
            }
            table.insert(array, insertIndex, insertValue)
            local ownerNode = fornt.groups:insertAt(insertIndex, temp)
            temp._ownerNode = ownerNode
            newGroupList = temp
        end

        local newInNode = fornt.newIn:insertAtTail(enemy)
        enemy.m_rowEntry = fornt
        enemy.m_rowMembership = "newIn"
        enemy.m_rowListNode = newInNode
        enemy.m_groupList = newGroupList
        enemy.m_groupNode = newGroupNode
    end)
end

--- 紧贴排布：按每只 enemy 当前 scale 重新打包 group 内 x 位置 ——
---   visualWidth[i] = enemy.m_collisionSize.width * scaleNow[i]
---   scaleNow 用 PaoKuMoveScaleCom 的同套公式（取本帧已更新的 y 现算，与下个 update 周期里
---   MoveScaleCom 看到的 scale 一致；避免拿到上一帧的滞后 scale），enemy 自己无 startScale /
---   maxScale 时退回 enemy:getScale() 兜底。
---   假设所有 enemy anchor.x = 0.5（项目里 enemy 默认设值），visualLeft = x - w/2、visualRight = x + w/2。
---   保持 group 当前 bounding box 中心不变：
---       center = (head.visualLeft + tail.visualRight) / 2
---       baseLeft = center - sumW / 2
---       enemy[i].x = baseLeft + cumWidth + widths[i] / 2  → 相邻 enemy 紧贴无缝
---   group 内 head/tail 顺序（head 最左、tail 最右）保留，因为我们按 traverseForward 顺序排布。
function PaoKuEnemySystem:_repositionGroupByScale(group, mapConfig, ease)
    if not group or group:getSize() < 2 then return end

    local birthY = mapConfig and mapConfig.enemyBirthPos and mapConfig.enemyBirthPos.y
    local minY = mapConfig and mapConfig.enemyMinY
    local total = (birthY and minY) and (birthY - minY) or 0

    local enemies, widths, sumW = {}, {}, 0
    group:traverseForward(function(e)
        local sz = e.m_collisionSize or e:getConfigType("collisionSize")
        if not sz then return end
        local startScale = e:getConfigType("startScale")
        local maxScale = e:getConfigType("maxScale")
        local scale
        if startScale and maxScale and total > 0 and ease then
            local t = (birthY - e:getPositionY()) / total
            if t < 0 then t = 0 elseif t > 1 then t = 1 end
            scale = startScale + ease(t) * (maxScale - startScale)
        else
            scale = e:getScale() or 1
        end
        local w = sz.width * scale
        table.insert(enemies, e)
        table.insert(widths, w)
        sumW = sumW + w
    end)
    if #enemies < 2 then return end

    local headW = widths[1]
    local tailW = widths[#widths]
    local visualLeft  = enemies[1]:getPositionX()        - headW * 0.5
    local visualRight = enemies[#enemies]:getPositionX() + tailW * 0.5
    local visualSpan  = visualRight - visualLeft

    -- 只在「整组紧贴后总宽 > head→tail 视觉跨度」时才重排——本职：scale 长大让相邻 enemy
    -- 互相挤压时按当前 scale 紧贴重排。
    --
    -- 反过来 sumW <= visualSpan 时，组内最多只剩 _mergeOverlappingGroupsOnXInLine / 浮点误差
    -- 留下的小缝隙；"中间死人留下的大空位"在 _removeEnemyFromMoveList 里已经把组拆成两半，
    -- 不可能再出现，所以这里安心 return，不再做任何 lerp / 强制收拢。
    if sumW <= visualSpan then
        return
    end

    local center = (visualLeft + visualRight) * 0.5
    local baseLeft = center - sumW * 0.5
    local cum = 0
    for i, e in ipairs(enemies) do
        e:setPositionX(baseLeft + cum + widths[i] * 0.5)
        cum = cum + widths[i]
    end
end

--- 一组敌人整体在 x 轴上的碰撞 AABB 边界（取并集）
function PaoKuEnemySystem:_groupCollisionXBounds(list)
    if not list or list:getSize() == 0 then
        return nil, nil
    end
    local headD = list:getHead()
    local tailD = list:getTail()
    local left = headD:getCollisionRect().x
    local rightRect = tailD:getCollisionRect()
    return left, rightRect.x + rightRect.width
end

--- 按 x 真归并：把 listA / listB 内的敌人按 enemy:getPositionX() 升序合并到 listA。
---   * 两个输入链表本身应按 x 单调递增（同组组内本就如此）；
---   * 即便 listB.left < listA.right（部分重叠 / 完全包含），合并后 listA 链表的 x 也严格非降，
---     这样后续 _groupCollisionXBounds 取 head/tail 拿 left/right 永远正确。
--- 同步刷新所有被搬走 / 留下 enemy 的 m_groupList / m_groupNode（指向新链表 + 新节点）。
function PaoKuEnemySystem:_mergeEnemyListsByPosX(listA, listB)
    -- 先把两条链表收集成数组，按 enemy 的当前 x 归并，再重建 listA
    local arrA, arrB = {}, {}
    local n = listA.head
    while n do arrA[#arrA + 1] = n.data; n = n.next end
    n = listB.head
    while n do arrB[#arrB + 1] = n.data; n = n.next end

    listA:clear()
    listB:clear()

    local i, j = 1, 1
    local lenA, lenB = #arrA, #arrB
    while i <= lenA and j <= lenB do
        local ea, eb = arrA[i], arrB[j]
        local pick
        if ea:getPositionX() <= eb:getPositionX() then
            pick = ea
            i = i + 1
        else
            pick = eb
            j = j + 1
        end
        local newNode = listA:insertAtTail(pick)
        pick.m_groupList = listA
        pick.m_groupNode = newNode
    end
    while i <= lenA do
        local newNode = listA:insertAtTail(arrA[i])
        arrA[i].m_groupList = listA
        arrA[i].m_groupNode = newNode
        i = i + 1
    end
    while j <= lenB do
        local newNode = listA:insertAtTail(arrB[j])
        arrB[j].m_groupList = listA
        arrB[j].m_groupNode = newNode
        j = j + 1
    end
    return listA
end

-- x 轴区间微小间隙内仍视为可合并（浮点）
local _MERGE_GROUP_X_EPS = 0.5

--- 同一水平行 v.groups：移动后若两组碰撞盒在 x 上重叠，则合并为一个新组
function PaoKuEnemySystem:_mergeOverlappingGroupsOnXInLine(v)
    if not v or not v.groups or v.groups:getSize() <= 1 then
        return
    end
    local arr = {}
    v.groups:traverseForward(function(list)
        if list:getSize() > 0 then
            local left, right = self:_groupCollisionXBounds(list)
            if left and right then
                table.insert(arr, { list = list, left = left, right = right })
            end
        end
    end)
    if #arr <= 1 then
        return
    end
    table.sort(arr, function(a, b)
        return a.left < b.left
    end)
    local merged = {}
    local cur = arr[1]
    for i = 2, #arr do
        local nxt = arr[i]
        local noOverlap = (cur.right <= nxt.left + _MERGE_GROUP_X_EPS)
            or (nxt.right <= cur.left - _MERGE_GROUP_X_EPS)
        if not noOverlap then
            cur.list = self:_mergeEnemyListsByPosX(cur.list, nxt.list)
            cur.left, cur.right = self:_groupCollisionXBounds(cur.list)
        else
            table.insert(merged, cur)
            cur = nxt
        end
    end
    table.insert(merged, cur)

    local newGroups = DoubleLinkedList.new()
    for _, g in ipairs(merged) do
        if g.list and g.list:getSize() > 0 then
            local ownerNode = newGroups:insertAtTail(g.list)
            g.list._ownerNode = ownerNode
        end
    end
    v.groups = newGroups
end

return PaoKuEnemySystem