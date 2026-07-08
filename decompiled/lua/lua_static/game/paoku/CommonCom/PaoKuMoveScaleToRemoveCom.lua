local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuMoveScaleToRemoveCom = class("PaoKuMoveScaleToRemoveCom", PaoKuGameObjCom)
-- 复用与 PaoKuMoveScaleCom 同一个 key_name，让 BlockUpdateCom / BarrelUpdateCom
-- 用 getCom("PaoKuMoveScaleCom") 直接拿到这个组件，UpdateCom 完全不用改。
PaoKuMoveScaleToRemoveCom.key_name = "PaoKuMoveScaleCom"

function PaoKuMoveScaleToRemoveCom:create(obj, param)
    local com = PaoKuMoveScaleToRemoveCom.new()
    com:init(obj, param)
    return com
end

function PaoKuMoveScaleToRemoveCom:init(obj, param)
    PaoKuMoveScaleToRemoveCom.super.init(self, obj, param)
    -- 与 PaoKuMoveScaleCom 同思路：mapConfig + startScale / maxScale 都是常量，
    -- block / barrel 数量虽然不如 enemy 多，但也每帧 update，省下来的 hash 查找累计可观。
    local mapConfig = obj:getGameCtrl():getMapConfig()
    self.m_birthY     = mapConfig.enemyBirthPos.y
    self.m_minY       = mapConfig.enemyMinY
    self.m_removeY    = mapConfig.removeY
    self.m_startScale = param.startScale or obj:getConfigType("startScale")
    self.m_maxScale   = param.maxScale   or obj:getConfigType("maxScale")
end

--- block / barrel 专用的"伪透视缩放"，分两段：
---   段 A：birthY → enemyMinY ，scale = startScale → maxScale（与 enemy 一致）
---   段 B：enemyMinY → removeY，scale = maxScale → maxScale * (1 + extraRatio)
---       extraRatio 由 PaoKuCommon.afterMinYExtraScaleRatio 控制，默认 0.15（15%）
--- 两段都走 PaoKuCommon.yProgressEase；段 A 端点 scale = maxScale，段 B 起点 scale = maxScale，
--- 数值连续。enemy 不走这条，保持 PaoKuMoveScaleCom 的单段行为。
function PaoKuMoveScaleToRemoveCom:update(dt)
    local obj = self.m_obj
    local startScale = self.m_startScale
    local maxScale = self.m_maxScale
    local birthY = self.m_birthY
    local minY = self.m_minY
    local removeY = self.m_removeY
    local ease = PaoKuCommon.yProgressEase or PaoKuCommon.easeLinear
    local ease2 = PaoKuCommon.easeLinear
    local y = obj:getPositionY()
    local scale
    if y >= minY then
        -- 段 A：birthY → enemyMinY
        local totalA = birthY - minY
        local tA = (totalA > 0) and (birthY - y) / totalA or 1
        if tA < 0 then tA = 0 end
        if tA > 1 then tA = 1 end
        scale = startScale + ease(tA) * (maxScale - startScale)
    else
        -- 段 B：enemyMinY → removeY，maxScale 基础上再放大 extraRatio
        local extraRatio = PaoKuCommon.afterMinYExtraScaleRatio or 0
        local totalB = minY - removeY
        local tB = (totalB > 0) and (minY - y) / totalB or 1
        if tB < 0 then tB = 0 end
        if tB > 1 then tB = 1 end
        scale = maxScale * (1 + extraRatio * ease2(tB))
    end
    obj:setScale(scale)
end

return PaoKuMoveScaleToRemoveCom
