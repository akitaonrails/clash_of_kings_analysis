local CollisionDir = {
    NONE = 1,
    LEFT = 2,
    RIGHT = 3,
    TOP = 4,
    BOTTOM = 5,
}

-- 模块级 scratch：避免每帧每敌人都 new table / new rect
-- 整个游戏逻辑是单线程 + 同步 update，调用链内用完即丢，不会冲突
local _tmpMoveDir     = {x = 0, y = 0}
local _tmpMoveStep    = {x = 0, y = 0}
local _tmpMoveStep2   = {x = 0, y = 0}
local _tmpPosY        = {x = 0, y = 0}
local _tmpPosX        = {x = 0, y = 0}
local _tmpPosBypass   = {x = 0, y = 0}
local _tmpPassDir     = {x = 0, y = 0}
local _tmpRectY       = {x = 0, y = 0, width = 0, height = 0}
local _tmpRectX       = {x = 0, y = 0, width = 0, height = 0}
local _tmpRectBypass  = {x = 0, y = 0, width = 0, height = 0}
local _tmpValueRect   = {x = 0, y = 0, width = 0, height = 0}
local _tmpObjRectNow  = {x = 0, y = 0, width = 0, height = 0}
local _tmpTargetRect  = {x = 0, y = 0, width = 0, height = 0}

local _resultY        = {type = CollisionDir.NONE, distance = 0, moveStep = _tmpPosY,       rect = _tmpRectY}
local _resultX        = {type = CollisionDir.NONE, distance = 0, moveStep = _tmpPosX,       rect = _tmpRectX}
local _resultBypass   = {type = CollisionDir.NONE, distance = 0, moveStep = _tmpPosBypass,  rect = _tmpRectBypass}
local _resultReturn   = {x = _resultX, y = _resultY, bypass = _resultBypass}

-- 方向候选表也预分配，避免每帧 {x=0, y=0} 成堆
local _dirPairY       = {{x = 0, y = 0}, {x = 0, y = -1}}
local _dirPairX       = {{x = 0, y = 0}, {x = 0, y = 0}} -- 第二个在 update 时按 moveDir.x 赋值
local _dirPairBypass  = {{x = 0, y = 0}, {x = 0, y = 0}} -- 第二个在 update 时按 passDir.x 赋值

local function getMoveDirection(pos, targetPos, out)
    local dx = targetPos.x - pos.x
    local dy = targetPos.y - pos.y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 1 then
        out.x = 0
        out.y = 0
        return out
    end
    out.x = dx / len
    -- 原逻辑：强制 y 为 -1（设计上敌人一直向下走）
    out.y = -1
    return out
end

-- rect1/rect2 都是标准 AABB table {x, y, width, height}，rect 已由调用方计算好
local function getCollisionDir(isY, rect1, rect2, offsetX, offsetY)
    -- 手写 rectIntersectsRect，避免 cc.rectIntersectsRect 胶水调用
    if rect1.x >= rect2.x + rect2.width or rect2.x >= rect1.x + rect1.width or
       rect1.y >= rect2.y + rect2.height or rect2.y >= rect1.y + rect1.height then
        return CollisionDir.NONE
    end

    if isY then
        local overlapY = rect1.height * 0.5 + rect2.height * 0.5 - (offsetY >= 0 and offsetY or -offsetY)
        if offsetY < 0 then
            return CollisionDir.BOTTOM, overlapY
        else
            return CollisionDir.TOP, overlapY
        end
    end

    local overlapX = rect1.width * 0.5 + rect2.width * 0.5 - (offsetX >= 0 and offsetX or -offsetX)
    if offsetX < 0 then
        return CollisionDir.LEFT, overlapX
    else
        return CollisionDir.RIGHT, overlapX
    end
end

local function correctPenetration(pos, rect1, rect2, dir)
    local playerHalfW = rect1.width * 0.5
    local playerHalfH = rect1.height * 0.5
    if dir == CollisionDir.LEFT then
        pos.x = rect2.x + rect2.width + playerHalfW + 0.1
    elseif dir == CollisionDir.RIGHT then
        pos.x = rect2.x - playerHalfW - 0.1
    elseif dir == CollisionDir.TOP then
        pos.y = rect2.y - playerHalfH - 0.1
    elseif dir == CollisionDir.BOTTOM then
        pos.y = rect2.y + rect2.height + playerHalfH + 0.1
    end
    return pos
end

local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuMoveToTargetCom = class("PaoKuMoveToTargetCom", PaoKuGameObjCom)
PaoKuMoveToTargetCom.key_name = "PaoKuMoveToTargetCom"

function PaoKuMoveToTargetCom:create(obj, param)
    local com = PaoKuMoveToTargetCom.new()
    com:init(obj, param)
    return com
end

function PaoKuMoveToTargetCom:init(obj, param)
    PaoKuMoveToTargetCom.super.init(self, obj, param)
end

-- 注意：此方法保留供外部调用；未在 update 热路径使用
function PaoKuMoveToTargetCom:onCollisionOther1(obj, moveStep, moveStep2)
    local position = obj:getPosition()
    local resultY = {
        type = CollisionDir.NONE,
        distance = math.huge,
    }
    local moveStepY = cc.pAdd(position, cc.p(0, moveStep.y))
    local rectY = obj:getCollisionRect(moveStepY)
    resultY.moveStep = moveStepY

    local resultX = {
        type = CollisionDir.NONE,
        distance = math.huge,
    }
    local moveStepX = cc.pAdd(position, cc.p(moveStep.x, 0))
    local rectX = obj:getCollisionRect(moveStepX)
    resultX.moveStep = moveStepX

    local fun = function(obj, value, isY, movePos, rect, result)
        if obj == value or not value:isCanCollisionOther() then
            return
        end
        local objPos = cc.p(obj:getPosition())
        local valuePos = cc.p(value:getPosition())
        local distance = cc.pGetDistance(objPos, valuePos)
        if distance > obj:getConfigType("collisionSize").width + value:getConfigType("collisionSize").width + 10 and 
           distance > obj:getConfigType("collisionSize").height + value:getConfigType("collisionSize").height + 10 then
            return
        end
        local offset = cc.pSub(valuePos, movePos)
        local dir, overlap = getCollisionDir(isY, rect, value:getCollisionRect(), offset.x, offset.y)
        local distance = math.abs(offset.y)
        if not isY then
            distance = math.abs(offset.x)
        end
        if dir ~= CollisionDir.NONE and distance < result.distance then
            result.type = dir
            result.target = value
            result.distance = distance
            result.overlap = overlap
        end
    end
    
    local list = obj:getSystem():getEnemyList()
    list:traverse(function(value)
        fun(obj, value, true, moveStepY, rectY, resultY)
        fun(obj, value, false, moveStepX, rectX, resultX)
    end)

    return {
        x = resultX,
        y = resultY,
    }
end

-- 热路径：所有中间 pos / rect 均为模块级 scratch，不产生临时 table
function PaoKuMoveToTargetCom:onCollisionOther(obj, moveStep, moveStep2, moveDir, passDir)
    local position = obj:getPosition()
    local posX, posY = position.x, position.y

    -- 重置结果：clear target 以免残留上一次引用
    _resultY.type = CollisionDir.NONE
    _resultY.distance = math.huge
    _resultY.target = nil
    _resultY.overlap = nil
    _tmpPosY.x = posX
    _tmpPosY.y = posY + moveStep.y
    obj:getCollisionRect(_tmpPosY, _tmpRectY)

    _resultX.type = CollisionDir.NONE
    _resultX.distance = math.huge
    _resultX.target = nil
    _resultX.overlap = nil
    _tmpPosX.x = posX + moveStep.x
    _tmpPosX.y = posY
    obj:getCollisionRect(_tmpPosX, _tmpRectX)

    _resultBypass.type = CollisionDir.NONE
    _resultBypass.distance = math.huge
    _resultBypass.target = nil
    _resultBypass.overlap = nil
    _tmpPosBypass.x = posX + moveStep2.x
    _tmpPosBypass.y = posY
    obj:getCollisionRect(_tmpPosBypass, _tmpRectBypass)

    local sys = obj:getSystem()
    local gridMap = sys:getGridMap()
    if not gridMap then
        return _resultReturn
    end

    -- 根据方向更新方向候选表的第二项（第一项永远是当前格）
    _dirPairX[2].x = (moveDir.x < 0) and -1 or 1
    _dirPairX[2].y = 0
    _dirPairBypass[2].x = (passDir.x < 0) and -1 or 1
    _dirPairBypass[2].y = 0

    -- 对 Y 扫描：自身格 + 下一格
    local gx, gy = sys:getGridPos(obj, _tmpPosY)
    for i = 1, 2 do
        local dir = _dirPairY[i]
        local col = gridMap[gx + dir.x]
        if col then
            local cell = col[gy + dir.y]
            if cell then
                for j = 1, #cell do
                    local value = cell[j]
                    if value ~= obj and value:isCanCollisionOther() then
                        value:getCollisionRect(nil, _tmpValueRect)
                        local offsetX = value.m_currentPos.x - _tmpPosY.x
                        local offsetY = value.m_currentPos.y - _tmpPosY.y
                        local d, overlap = getCollisionDir(true, _tmpRectY, _tmpValueRect, offsetX, offsetY)
                        if d ~= CollisionDir.NONE then
                            local absY = offsetY >= 0 and offsetY or -offsetY
                            if absY < _resultY.distance then
                                _resultY.type = d
                                _resultY.target = value
                                _resultY.distance = absY
                                _resultY.overlap = overlap
                            end
                        end
                    end
                end
            end
        end
    end

    -- 对 X 扫描：自身格 + 水平邻格
    gx, gy = sys:getGridPos(obj, _tmpPosX)
    for i = 1, 2 do
        local dir = _dirPairX[i]
        local col = gridMap[gx + dir.x]
        if col then
            local cell = col[gy + dir.y]
            if cell then
                for j = 1, #cell do
                    local value = cell[j]
                    if value ~= obj and value:isCanCollisionOther() then
                        value:getCollisionRect(nil, _tmpValueRect)
                        local offsetX = value.m_currentPos.x - _tmpPosX.x
                        local offsetY = value.m_currentPos.y - _tmpPosX.y
                        local d, overlap = getCollisionDir(false, _tmpRectX, _tmpValueRect, offsetX, offsetY)
                        if d ~= CollisionDir.NONE then
                            local absX = offsetX >= 0 and offsetX or -offsetX
                            if absX < _resultX.distance then
                                _resultX.type = d
                                _resultX.target = value
                                _resultX.distance = absX
                                _resultX.overlap = overlap
                            end
                        end
                    end
                end
            end
        end
    end

    -- 对 Bypass（横向绕过）扫描
    gx, gy = sys:getGridPos(obj, _tmpPosBypass)
    for i = 1, 2 do
        local dir = _dirPairBypass[i]
        local col = gridMap[gx + dir.x]
        if col then
            local cell = col[gy + dir.y]
            if cell then
                for j = 1, #cell do
                    local value = cell[j]
                    if value ~= obj and value:isCanCollisionOther() then
                        value:getCollisionRect(nil, _tmpValueRect)
                        local offsetX = value.m_currentPos.x - _tmpPosBypass.x
                        local offsetY = value.m_currentPos.y - _tmpPosBypass.y
                        local d, overlap = getCollisionDir(false, _tmpRectBypass, _tmpValueRect, offsetX, offsetY)
                        if d ~= CollisionDir.NONE then
                            local absX = offsetX >= 0 and offsetX or -offsetX
                            if absX < _resultBypass.distance then
                                _resultBypass.type = d
                                _resultBypass.target = value
                                _resultBypass.distance = absX
                                _resultBypass.overlap = overlap
                            end
                        end
                    end
                end
            end
        end
    end

    return _resultReturn
end

function PaoKuMoveToTargetCom:update(dt, targetPos)
    local obj = self.m_obj
    -- 1 计算移动方向
    local lastPos = obj:getPosition()
    local lastX, lastY = lastPos.x, lastPos.y

    local moveDir = getMoveDirection(lastPos, targetPos, _tmpMoveDir)
    if moveDir.x == 0 and moveDir.y == 0 then
        obj:setPosition(cc.p(targetPos.x, targetPos.y))
        obj:setDirection(PaoKuCommon.EnemyMoveDirection.Down)
        return
    end

    -- 2 计算移动步长
    local speedAbs = obj.m_speedAbs
    if not speedAbs then
        speedAbs = math.abs(obj:getConfigType("speed"))
    end
    local stepLen = speedAbs * dt
    _tmpMoveStep.x = moveDir.x * stepLen
    _tmpMoveStep.y = moveDir.y * stepLen

    local mapConfig = obj:getGameCtrl():getMapConfig()
    local passDirX = (lastX < mapConfig.centerX) and -1 or 1
    _tmpMoveStep2.x = passDirX * stepLen
    _tmpMoveStep2.y = 0

    _tmpPassDir.x = passDirX
    _tmpPassDir.y = 0

    local collisionData = self:onCollisionOther(obj, _tmpMoveStep, _tmpMoveStep2, moveDir, _tmpPassDir)

    -- 最终写入位置的闭包：
    -- 网格改为单写：这里只 setPosition，格子同步由 EnemySystem:updateMove 在遍历后统一调用
    -- _updateEnemyGridAfterMove(value) 维护，避免双写与 m_gridPos 不同步问题
    local fun = function(finalX, finalY)
        if finalY < targetPos.y then
            finalY = targetPos.y
        end

        local temp = obj:getGameCtrl():getSidePos(finalY)
        if finalX < temp.leftPos.x then
            finalX = temp.leftPos.x
        elseif finalX > temp.rightPos.x then
            finalX = temp.rightPos.x
        end

        -- setPosition 会直接引用传入的 table 作为 m_currentPos；必须 new 以免后续 scratch 被覆盖时把 m_currentPos 也改了
        local newPos = cc.p(finalX, finalY)
        obj:setPosition(newPos)
        self:setObjDirection(lastX, lastY, newPos, obj, targetPos)
    end

    -- bypass：若 Y 方向被顶住、且自己几乎贴在目标身上，尝试横向绕过
    if collisionData.y.type == CollisionDir.BOTTOM then
        local target = collisionData.y.target
        obj:getCollisionRect(nil, _tmpObjRectNow)
        target:getCollisionRect(nil, _tmpTargetRect)
        if target.m_currentPos.y - lastY - _tmpObjRectNow.height * 0.5 - _tmpTargetRect.height * 0.5 < 0.1 then
            local bx, by
            if collisionData.bypass.type == CollisionDir.NONE then
                bx = _tmpPosBypass.x
                by = _tmpPosBypass.y
            else
                collisionData.bypass.target:getCollisionRect(nil, _tmpTargetRect)
                correctPenetration(_tmpPosBypass, _tmpObjRectNow, _tmpTargetRect, collisionData.bypass.type)
                bx = _tmpPosBypass.x
                by = _tmpPosBypass.y
            end
            fun(bx, by)
            return
        end
    end

    local finalX, finalY
    if collisionData.y.type ~= CollisionDir.NONE and collisionData.x.type ~= CollisionDir.NONE
        and collisionData.y.target == collisionData.x.target then
        local dir = collisionData.y.overlap < collisionData.x.overlap and collisionData.y.type or collisionData.x.type
        -- 组合修正：以 obj 当前位置 + moveStep 做起点，用同一个 target 的 rect 修正到不穿模的位置
        _tmpPosY.x = lastX + _tmpMoveStep.x
        _tmpPosY.y = lastY + _tmpMoveStep.y
        obj:getCollisionRect(nil, _tmpObjRectNow)
        collisionData.y.target:getCollisionRect(nil, _tmpTargetRect)
        correctPenetration(_tmpPosY, _tmpObjRectNow, _tmpTargetRect, dir)
        finalX = _tmpPosY.x
        finalY = _tmpPosY.y
    else
        if collisionData.y.type ~= CollisionDir.NONE then
            obj:getCollisionRect(nil, _tmpObjRectNow)
            collisionData.y.target:getCollisionRect(nil, _tmpTargetRect)
            correctPenetration(_tmpPosY, _tmpObjRectNow, _tmpTargetRect, collisionData.y.type)
        end
        if collisionData.x.type ~= CollisionDir.NONE then
            obj:getCollisionRect(nil, _tmpObjRectNow)
            collisionData.x.target:getCollisionRect(nil, _tmpTargetRect)
            correctPenetration(_tmpPosX, _tmpObjRectNow, _tmpTargetRect, collisionData.x.type)
        end
        finalX = _tmpPosX.x
        finalY = _tmpPosY.y
    end

    fun(finalX, finalY)
end

function PaoKuMoveToTargetCom:setObjDirection(lastX, lastY, pos, obj, targetPos)
    local dy = lastY - pos.y
    if dy > 0.1 then
        obj:setDirection(PaoKuCommon.EnemyMoveDirection.Down)
    elseif pos.x - lastX < -0.1 and pos.y <= targetPos.y then
        obj:setDirection(PaoKuCommon.EnemyMoveDirection.Left)
    elseif pos.x - lastX > 0.1 and pos.y <= targetPos.y then
        obj:setDirection(PaoKuCommon.EnemyMoveDirection.Right)
    else
        -- obj:setDirection(PaoKuCommon.EnemyMoveDirection.Down)
    end
end

return PaoKuMoveToTargetCom
