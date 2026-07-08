local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local SingleLinkedList = require("game.paoku.CommonUtil.SingleLinkedList")
local PaoKuBlockSystem = class("PaoKuBlockSystem")

function PaoKuBlockSystem:create(ctrl)
    local com = PaoKuBlockSystem.new()
    com:init(ctrl)
    return com
end

function PaoKuBlockSystem:init(ctrl)
    self.m_ctrl = ctrl
    self.m_blockList = SingleLinkedList.new()
    self.m_blockCach = {}
    self.m_removeArray = {}
    -- 障碍物空间网格：略大于常见板子尺寸，减少每格内物体数量
    self.m_spatialCellW = 140
    self.m_spatialCellH = 50
    self.m_blockSpatialGrid = nil

    self:updateConfig()
end

function PaoKuBlockSystem:updateConfig()
    local config = self.m_ctrl:getConfigByType(PaoKuCommon.ConfigurationType.Block)
    for index, value in ipairs(PaoKuCommon.BlockConfig) do
        local temp = config[index]
        if temp then
            -- value.speed = -tonumber(temp.speed)
        end
    end
end

function PaoKuBlockSystem:reset()
    self:updateAfterCollision()
    local array = {}
    self.m_blockList:traverse(function(value)
        table.insert(array, value)
    end)
    for index, value in ipairs(array) do
        self:recycleBlock(value)
    end
    self.m_blockSpatialGrid = nil
end

function PaoKuBlockSystem:addBlock(index, param)
    local config = clone(PaoKuCommon.BlockConfig[index])
    for index, value in pairs(param) do
        config[index] = value
    end
    local block = nil
    if #self.m_blockCach > 0 then
        block = table.remove(self.m_blockCach, #self.m_blockCach)
        block:init(config)
        local spriteCom = block:getCom("PaoKuBlockSpriteCom")
        spriteCom:init(block, config)
        local moveToEndCom = block:getCom("PaoKuMoveToEndCom")
        moveToEndCom:init(block, config)
        local updateCom = block:getCom("PaoKuBlockUpdateCom")
        updateCom:init(block, config)
        local moveScaleCom = block:getCom("PaoKuMoveScaleCom")
        moveScaleCom:init(block, config)
    else
        block = Drequire("game.paoku.Block.PaoKuBlock"):create(self.m_ctrl, self, config)
        local spriteCom = Drequire("game.paoku.Block.PaoKuBlockSpriteCom"):create(block, config)
        local moveToEndCom = Drequire("game.paoku.CommonCom.PaoKuMoveToEndCom"):create(block, config)
        local updateCom = Drequire("game.paoku.Block.PaoKuBlockUpdateCom"):create(block, config)
        local moveScaleCom = Drequire("game.paoku.CommonCom.PaoKuMoveScaleToRemoveCom"):create(block, config)
    end
    -- 缓存 com 引用，UpdateCom 每帧不再 3 次 getCom
    block:cacheComRefs()
    -- 缓存 node：recycleBlock 可以 O(1) removeNode，原来 removeByValue 是 O(B)
    block.m_listNode = self.m_blockList:insertAtTail(block)
    self.m_blockSpatialGrid = nil
end

function PaoKuBlockSystem:updateMove(dt)
    if not self.m_blockList or self.m_blockList.size == 0 then
        self.m_blockSpatialGrid = {}
        return
    end
    local mapConfig = self.m_ctrl:getMapConfig()
    local removeY = mapConfig.removeY
    local array = {}
    self.m_blockList:traverse(function(value)
        if not value:isState(PaoKuCommon.BarrierState.Live) then
            return
        end
        
        local com = value:getCom("PaoKuBlockUpdateCom")
        com:update(dt)

        local pos = value:getPosition()
        if pos.y <= removeY then
            table.insert(array, value)
        end
    end)
    for index, value in ipairs(array) do
        self:recycleBlock(value)
    end
    self:rebuildBlockSpatialGrid()
end

function PaoKuBlockSystem:rebuildBlockSpatialGrid()
    if not self.m_blockList or self.m_blockList.size == 0 then
        self.m_blockSpatialGrid = {}
        return
    end
    local grid = {}
    local cellW = self.m_spatialCellW
    local cellH = self.m_spatialCellH
    local mapConfig = self.m_ctrl:getMapConfig()
    local left = mapConfig.leftPos.x
    local bottom = mapConfig.bottom_y
    self.m_blockList:traverse(function(block)
        if not block:isState(PaoKuCommon.BarrierState.Live) then
            return
        end
        local r = block:getRect()
        local minGx = math.floor((r.x - left) / cellW)
        local maxGx = math.floor((r.x + r.width - left) / cellW)
        local minGy = math.floor((r.y - bottom) / cellH)
        local maxGy = math.floor((r.y + r.height - bottom) / cellH)
        for gx = minGx, maxGx do
            if not grid[gx] then
                grid[gx] = {}
            end
            for gy = minGy, maxGy do
                if not grid[gx][gy] then
                    grid[gx][gy] = {}
                end
                table.insert(grid[gx][gy], block)
            end
        end
    end)
    self.m_blockSpatialGrid = grid
end

function PaoKuBlockSystem:recycleBlock(block)
    if block.m_listNode then
        -- O(1) 删除：依赖 addBlock 时缓存的 node
        self.m_blockList:removeNode(block.m_listNode)
        block.m_listNode = nil
    else
        self.m_blockList:removeByValue(block)
    end
    table.insert(self.m_blockCach, block)
    block:recycle()
end

function PaoKuBlockSystem:updateAfterCollision()
    for index, value in ipairs(self.m_removeArray) do
        self:recycleBlock(value)
    end
end

function PaoKuBlockSystem:onCollisionBullet(bullet)
    if not self.m_blockList then
        return
    end
    local rect1 = bullet:getRect()
    local grid = self.m_blockSpatialGrid
    if not grid then
        self:rebuildBlockSpatialGrid()
        grid = self.m_blockSpatialGrid
    end
    local cellW = self.m_spatialCellW
    local cellH = self.m_spatialCellH
    local mapConfig = self.m_ctrl:getMapConfig()
    local left = mapConfig.leftPos.x
    local bottom = mapConfig.bottom_y
    local minGx = math.floor((rect1.x - left) / cellW)
    local maxGx = math.floor((rect1.x + rect1.width - left) / cellW)
    local minGy = math.floor((rect1.y - bottom) / cellH)
    local maxGy = math.floor((rect1.y + rect1.height - bottom) / cellH)
    local checked = {}
    local isCollide = false
    for gx = minGx, maxGx do
        local col = grid[gx]
        if col then
            for gy = minGy, maxGy do
                local cell = col[gy]
                if cell then
                    for i = 1, #cell do
                        local value = cell[i]
                        if not checked[value] then
                            checked[value] = true
                            if value:isState(PaoKuCommon.BarrierState.Live) then
                                local rect2 = value:getRect()
                                if cc.rectIntersectsRect(rect1, rect2) then
                                    value:onCollisionBullet(bullet)
                                    bullet:onCollision()
                                    isCollide = true
                                    return isCollide
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return isCollide
end

function PaoKuBlockSystem:onCollisionSoldiers(list)
    local collideData = {
        isCollide = false,
        value = 0
    }
    local grid = self.m_blockSpatialGrid
    if not grid then
        self:rebuildBlockSpatialGrid()
        grid = self.m_blockSpatialGrid
    end
    local cellW = self.m_spatialCellW
    local cellH = self.m_spatialCellH
    local mapConfig = self.m_ctrl:getMapConfig()
    local left = mapConfig.leftPos.x
    local bottom = mapConfig.bottom_y
    local candidateSet = {}
    -- 每帧只取一次士兵矩形；保留士兵引用以便新兵对灭队板免疫判断
    local soldierRects = {}
    local soldiers = {}
    local ns = 0
    list:traverse(function(soldier)
        ns = ns + 1
        soldierRects[ns] = soldier:getRect()
        soldiers[ns] = soldier
    end)
    for i = 1, ns do
        local rect1 = soldierRects[i]
        local minGx = math.floor((rect1.x - left) / cellW)
        local maxGx = math.floor((rect1.x + rect1.width - left) / cellW)
        local minGy = math.floor((rect1.y - bottom) / cellH)
        local maxGy = math.floor((rect1.y + rect1.height - bottom) / cellH)
        for gx = minGx, maxGx do
            local col = grid[gx]
            if col then
                for gy = minGy, maxGy do
                    local cell = col[gy]
                    if cell then
                        for j = 1, #cell do
                            candidateSet[cell[j]] = true
                        end
                    end
                end
            end
        end
    end
    local useSpatial = next(candidateSet) ~= nil
    -- 先结算 hp>0（加人等奖励板），再结算 hp<=0（灭队/零值板），避免与杀板重叠时先判死
    local function tryHit(positiveOnly)
        self.m_blockList:traverse(function(value)
            if not value:isState(PaoKuCommon.BarrierState.Live) then
                return
            end
            if useSpatial and not candidateSet[value] then
                return
            end
            local hp = value:getHp()
            if positiveOnly then
                if hp <= 0 then
                    return
                end
            else
                if hp > 0 then
                    return
                end
            end
            local rect2 = value:getRect()
            for i = 1, ns do
                if cc.rectIntersectsRect(soldierRects[i], rect2) then
                    if not positiveOnly and hp < 0 and soldiers[i]:shouldIgnoreNegativeBlockCollision() then
                    else
                        collideData.isCollide = true
                        collideData.value = hp
                        value:onCollisionSoldier()
                        return true
                    end
                end
            end
        end)
        return false
    end
    if tryHit(true) then
        return collideData
    end
    tryHit(false)
    return collideData
end

function PaoKuBlockSystem:getDeadAnimationFrames()
    if not self.m_frames then
        self.m_frames = {}
    end
    if self.m_frames.dead then
        return self.m_frames.dead
    end
    local frames = {}
    for i=1,10 do
        local sprName = "paoku_gun_box_"..i..".png"
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        if sf then
            table.insert(frames, sf)
        else
            break
        end
    end
    self.m_frames.dead = frames
    return frames
end

return PaoKuBlockSystem