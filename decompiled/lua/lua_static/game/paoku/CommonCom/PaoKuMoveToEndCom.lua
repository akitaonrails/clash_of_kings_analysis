local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuMoveToEndCom = class("PaoKuMoveToEndCom", PaoKuGameObjCom)
PaoKuMoveToEndCom.key_name = "PaoKuMoveToEndCom"

function PaoKuMoveToEndCom:create(obj, param)
    local com = PaoKuMoveToEndCom.new()
    com:init(obj, param)
    return com
end

function PaoKuMoveToEndCom:init(obj, param)
    PaoKuMoveToEndCom.super.init(self, obj, param)
    self:setRotation(obj, param)
    -- 缓存 update 热路径的常量字段：
    --   * mapConfig.enemyBirthPos.y / enemyMinY 是关卡级常量
    --   * config.startPos / config.speed 也是 obj 生命周期常量
    -- 避免每帧 getGameCtrl→getMapConfig + 多次 getConfigType hash 查找。
    local mapConfig = obj:getGameCtrl():getMapConfig()
    self.m_birthY   = mapConfig.enemyBirthPos.y
    self.m_minY     = mapConfig.enemyMinY
    self.m_startPos = param.startPos
    self.m_speed    = param.speed
end

function PaoKuMoveToEndCom:setRotation(obj, param)
    local mapConfig = obj:getGameCtrl():getMapConfig()
    local posData =  obj:getGameCtrl():getSidePos(param.startPos.y)
    local rotation = 0
    if param.startPos.x < mapConfig.centerX then
        rotation = (1 - (param.startPos.x - posData.leftPos.x) / (mapConfig.centerX - posData.leftPos.x)) * mapConfig.leftRotation
    else
        rotation = (param.startPos.x - mapConfig.centerX) / (posData.rightPos.x - mapConfig.centerX) * mapConfig.rightRotation
    end
    obj:setRotation(rotation)
end

--- 与 PaoKuEnemySystem._getYSpeedFactor / PaoKuMoveScaleCom 共用同一套伪透视：
---   t = (mapConfig.enemyBirthPos.y - currentY) / (mapConfig.enemyBirthPos.y - mapConfig.enemyMinY)
---   factor = ySpeedFactorMin + ease(t) * (ySpeedFactorMax - ySpeedFactorMin)
--- 标度故意用 mapConfig 写死值（不受动态 enemyMinY 影响）。
--- ease 未配置时返回 1（等价于关闭伪透视、回到匀速）。
function PaoKuMoveToEndCom:_getSpeedFactor()
    local ease = PaoKuCommon.yProgressEase
    if not ease then
        return 1
    end
    local birthY = self.m_birthY
    local minY = self.m_minY
    local total = birthY - minY
    if not total or total <= 0 then
        return 1
    end
    local fMin = PaoKuCommon.ySpeedFactorMin or 1
    local fMax = PaoKuCommon.ySpeedFactorMax or fMin
    local t = (birthY - self.m_obj:getPositionY()) / total
    if t < 0 then t = 0 end
    if t > 1 then t = 1 end
    return fMin + ease(t) * (fMax - fMin)
end

function PaoKuMoveToEndCom:update(dt)
    local obj = self.m_obj
    -- 用 factor 缩放 dt 累加到 m_t；位置公式不变，整条飞行方向不变，只是行进速度按曲线变化
    local factor = self:_getSpeedFactor()
    obj.m_t = obj.m_t + dt * factor
    local rot = obj.m_rotation
    local vx
    if rot > 0 then
        vx = -math.sin(rot * math.pi / 180)
    else
        vx = math.sin(-rot * math.pi / 180)
    end
    -- 原公式 vy 在三角分支算完后又被硬覆盖成 1，相当于纯 y 方向直推；保留该行为
    local vy = 1
    local startPos = self.m_startPos
    local speed = self.m_speed
    local x = startPos.x + vx * (speed >= 0 and speed or -speed) * obj.m_t
    local y = startPos.y + vy * speed * obj.m_t
    -- 直接原地写 X/Y，不构造新表也不替换 m_currentPos 表本身，
    -- 避免 setPosition(cc.p(...)) 每帧产生一个 cc.p，也避开「外部持有 m_currentPos 引用
    -- 被替换成别的表」带来的别名歧义。
    obj:setPositionX(x)
    obj:setPositionY(y)
end

return PaoKuMoveToEndCom