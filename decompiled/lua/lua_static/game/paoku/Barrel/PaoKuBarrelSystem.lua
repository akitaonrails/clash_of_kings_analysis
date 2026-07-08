local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local SingleLinkedList = require("game.paoku.CommonUtil.SingleLinkedList")
local PaoKuBarrelSystem = class("PaoKuBarrelSystem")

function PaoKuBarrelSystem:create(ctrl)
    local com = PaoKuBarrelSystem.new()
    com:init(ctrl)
    return com
end

function PaoKuBarrelSystem:init(ctrl)
    self.m_ctrl = ctrl
    self.m_barrelList = SingleLinkedList.new()
    self.m_barrelCach = {}
    self.m_removeArray = {}
    self.m_spatialCellW = 160
    self.m_spatialCellH = 80
    self.m_barrelSpatialGrid = nil
    self:updateConfig()
end

function PaoKuBarrelSystem:updateConfig()
    local config = self.m_ctrl:getConfigByType(PaoKuCommon.ConfigurationType.Barrel)
    for index, value in pairs(PaoKuCommon.BarrelConfig) do
        local temp = config[index]
        if temp then
            -- value.speed = -tonumber(temp.speed)
            value.hurt = tonumber(temp.hurt)
        end
    end
end

function PaoKuBarrelSystem:reset()
    self:updateAfterCollision()
    local array = {}
    self.m_barrelList:traverse(function(value)
        table.insert(array, value)
    end)
    for index, value in ipairs(array) do
        self:recycleBarrel(value)
    end
    self.m_barrelSpatialGrid = nil
end

function PaoKuBarrelSystem:addBarrel(id, param)
    local config = clone(PaoKuCommon.BarrelConfig[id])
    for index, value in pairs(param) do
        config[index] = value
    end
    local obj = nil
    if #self.m_barrelCach > 0 then
        obj = table.remove(self.m_barrelCach, #self.m_barrelCach)
        obj:init(config)
        local spriteCom = obj:getCom("PaoKuBarrelSpriteCom")
        spriteCom:init(obj, config)
        local moveToEndCom = obj:getCom("PaoKuMoveToEndCom")
        moveToEndCom:init(obj, config)
        local updateCom = obj:getCom("PaoKuBarrelUpdateCom")
        updateCom:init(obj, config)
        local moveScaleCom = obj:getCom("PaoKuMoveScaleCom")
        moveScaleCom:init(obj, config)
    else
        obj = Drequire("game.paoku.Barrel.PaoKuBarrel"):create(self.m_ctrl, self, config)
        local spriteCom = Drequire("game.paoku.Barrel.PaoKuBarrelSpriteCom"):create(obj, config)
        local moveToEndCom = Drequire("game.paoku.CommonCom.PaoKuMoveToEndCom"):create(obj, config)
        local updateCom = Drequire("game.paoku.Barrel.PaoKuBarrelUpdateCom"):create(obj, config)
        local moveScaleCom = Drequire("game.paoku.CommonCom.PaoKuMoveScaleToRemoveCom"):create(obj, config)
    end
    obj:showMoveAnimation()
    -- 缓存 com 引用，UpdateCom 每帧不再 3 次 getCom
    obj:cacheComRefs()
    -- 缓存 node：recycleBarrel 可以 O(1) removeNode
    obj.m_listNode = self.m_barrelList:insertAtTail(obj)
    self.m_barrelSpatialGrid = nil
end

function PaoKuBarrelSystem:updateMove(dt)
    if not self.m_barrelList or self.m_barrelList.size == 0 then
        self.m_barrelSpatialGrid = {}
        return
    end
    local mapConfig = self.m_ctrl:getMapConfig()
    local removeY = mapConfig.removeY
    local array = {}
    self.m_barrelList:traverse(function(value)
        if not value:isState(PaoKuCommon.BarrierState.Live) then
            return
        end
        local com = value:getCom("PaoKuBarrelUpdateCom")
        com:update(dt)
        local pos = value:getPosition()
        if pos.y <= removeY then
            table.insert(array, value)
        end
    end)
    for index, value in ipairs(array) do
        self:recycleBarrel(value)
    end
    self:rebuildBarrelSpatialGrid()
end

function PaoKuBarrelSystem:rebuildBarrelSpatialGrid()
    if not self.m_barrelList or self.m_barrelList.size == 0 then
        self.m_barrelSpatialGrid = {}
        return
    end
    local grid = {}
    local cellW = self.m_spatialCellW
    local cellH = self.m_spatialCellH
    local mapConfig = self.m_ctrl:getMapConfig()
    local left = mapConfig.leftPos.x
    local bottom = mapConfig.bottom_y
    self.m_barrelList:traverse(function(barrel)
        if not barrel:isState(PaoKuCommon.BarrierState.Live) then
            return
        end
        local r = barrel:getRect()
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
                table.insert(grid[gx][gy], barrel)
            end
        end
    end)
    self.m_barrelSpatialGrid = grid
end

function PaoKuBarrelSystem:recycleBarrel(barrel)
    if barrel.m_listNode then
        self.m_barrelList:removeNode(barrel.m_listNode)
        barrel.m_listNode = nil
    else
        self.m_barrelList:removeByValue(barrel)
    end
    table.insert(self.m_barrelCach, barrel)
    barrel:recycle()
end

function PaoKuBarrelSystem:updateAfterCollision()
    for index, value in ipairs(self.m_removeArray) do
        self:recycleBarrel(value)
    end
end

function PaoKuBarrelSystem:getMoveToEndFun()
    local func = function(obj, dt)
        obj.m_t = obj.m_t + dt
        local vx = 0
        local vy = 0
        if obj.m_rotation > 0 then
            vx = -math.sin(obj.m_rotation * math.pi / 180)
            vy = math.cos(obj.m_rotation * math.pi / 180)
        else
            vx = math.sin(math.abs(obj.m_rotation) * math.pi / 180)
            vy = math.cos(math.abs(obj.m_rotation) * math.pi / 180)
        end
        local speed = obj:getConfigType("speed")
        local startPos = obj:getConfigType("startPos")
        local x = startPos.x + vx * math.abs(speed) * obj.m_t
        local y = startPos.y + vy * speed * obj.m_t
        obj:setPosition(cc.p(x, y))
        --obj:updateSpritePosition()
    end
    return func
end

function PaoKuBarrelSystem:getAnimationFrames(action)
    if not self.m_frames then
        self.m_frames = {}
    end
    if self.m_frames[action] then
        return self.m_frames[action]
    end
    local frames = {}
    for i=0, 50 do
        --local sprName = "paoku_gun_box_"..i..".png"
        local sprName = "Mutong@"..action.."_"..i..".png"
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprName)
        if sf then
            table.insert(frames, sf)
        else
            break
        end
    end
    self.m_frames[action] = frames
    return frames
end

-- 碰撞

function PaoKuBarrelSystem:onCollisionBullet(bullet)
    if not self.m_barrelList then
        return
    end
    local rect1 = bullet:getRect()
    local grid = self.m_barrelSpatialGrid
    if not grid then
        self:rebuildBarrelSpatialGrid()
        grid = self.m_barrelSpatialGrid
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

function PaoKuBarrelSystem:onCollisionSoldiers(list)
    local grid = self.m_barrelSpatialGrid
    if not grid then
        self:rebuildBarrelSpatialGrid()
        grid = self.m_barrelSpatialGrid
    end
    local cellW = self.m_spatialCellW
    local cellH = self.m_spatialCellH
    local mapConfig = self.m_ctrl:getMapConfig()
    local left = mapConfig.leftPos.x
    local bottom = mapConfig.bottom_y
    local candidateSet = {}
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
    self.m_barrelList:traverse(function(value)
        if not value:isState(PaoKuCommon.BarrierState.Live) then
            return
        end
        if useSpatial and not candidateSet[value] then
            return
        end
        local rect2 = value:getRect()
        local isCollide = false
        for i = 1, ns do
            if cc.rectIntersectsRect(soldierRects[i], rect2) then
                soldiers[i]:beAttacked(value)
                isCollide = true
            end
        end
        if isCollide then
            value:onCollisionSoldier()
        end
    end)
end

function PaoKuBarrelSystem:brokenBarrel(type, config)
    self.m_ctrl:brokenBarrel(type, config)
end

function PaoKuBarrelSystem:flyWeaopn(barrel, fun)
    if barrel:getConfigType("barrelType") ~= PaoKuCommon.BarrelType.Weapon then
        return
    end
    local spriteType = CCLoadSprite:createSprite("")
    local layer = self.m_ctrl:getView():getUpEffectLayer2()
    layer:addChild(spriteType)
    local barrelType = barrel:getCom("PaoKuBarrelType")
    spriteType:setPosition(barrel:getPosition())
    spriteType:setScale(0.5)
    spriteType:setSpriteFrame(CCLoadSprite:call("loadResource", barrelType:getSpriteName(barrelType:getParam())))
    local target = self.m_ctrl:getPlayerPos()
    local action = cc.MoveTo:create(0.5, target)
    local action2 = cc.CallFunc:create(function()
        spriteType:removeFromParent()
        fun()
    end)
    local seq = cc.Sequence:create(action, action2)
    spriteType:runAction(seq)
end

return PaoKuBarrelSystem