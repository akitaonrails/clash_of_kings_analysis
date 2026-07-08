local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuMoveScaleCom = class("PaoKuMoveScaleCom", PaoKuGameObjCom)
PaoKuMoveScaleCom.key_name = "PaoKuMoveScaleCom"

function PaoKuMoveScaleCom:create(obj, param)
    local com = PaoKuMoveScaleCom.new()
    com:init(obj, param)
    return com
end

function PaoKuMoveScaleCom:init(obj, param)
    PaoKuMoveScaleCom.super.init(self, obj, param)
    -- 把每帧 update 都要读的几个量在 init 阶段 cache 到 com 本身，避免每帧：
    --   getGameCtrl() → getMapConfig() → enemyBirthPos.y / enemyMinY
    --   getConfigType("startScale") / ("maxScale")  (m_config 表 hash 查找)
    -- 这些值在 enemy/block/barrel 生命周期内都是常量；mapConfig 也是关卡级常量。
    -- 60+ 个物体 × 30fps，省下的就是几千次/秒不必要的 hash 查找。
    local mapConfig = obj:getGameCtrl():getMapConfig()
    self.m_birthY     = mapConfig.enemyBirthPos.y
    self.m_minY       = mapConfig.enemyMinY
    self.m_startScale = param.startScale or obj:getConfigType("startScale")
    self.m_maxScale   = param.maxScale   or obj:getConfigType("maxScale")
end

function PaoKuMoveScaleCom:update(dt)
    local obj = self.m_obj
    -- t 与 PaoKuEnemySystem._getYSpeedFactor 用同一套基准：
    --   mapConfig.enemyBirthPos.y(远) → mapConfig.enemyMinY(近)
    local birthY = self.m_birthY
    local minY = self.m_minY
    local total = birthY - minY
    local t = 1
    if total > 0 then
        t = (birthY - obj:getPositionY()) / total
        if t < 0 then t = 0 end
        if t > 1 then t = 1 end
    end
    -- scale 沿用与 y 速度同一条缓动曲线（默认 easeInSine：先慢后快）
    local ease = PaoKuCommon.yProgressEase or PaoKuCommon.easeLinear
    local progress = ease(t)
    obj:setScale(self.m_startScale + progress * (self.m_maxScale - self.m_startScale))
end

return PaoKuMoveScaleCom