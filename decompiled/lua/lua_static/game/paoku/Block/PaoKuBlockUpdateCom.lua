local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuBlockUpdateCom = class("PaoKuBlockUpdateCom", PaoKuGameObjCom)
PaoKuBlockUpdateCom.key_name = "PaoKuBlockUpdateCom"

function PaoKuBlockUpdateCom:create(obj, param)
    local com = PaoKuBlockUpdateCom.new()
    com:init(obj, param)
    return com
end

function PaoKuBlockUpdateCom:init(obj, param)
    PaoKuBlockUpdateCom.super.init(self, obj, param)
end

function PaoKuBlockUpdateCom:update(dt)
    local obj = self.m_obj
    -- 缓存的 com 引用由 PaoKuBlockSystem:addBlock 末尾 block:cacheComRefs() 写入；
    -- 首次进来还没缓存则现取并补缓存，避免每帧 3 次 m_com hash 查找
    local moveToEndCom = obj.m_moveToEndCom or obj:getCom("PaoKuMoveToEndCom")
    moveToEndCom:update(dt)
    local moveScaleCom = obj.m_moveScaleCom or obj:getCom("PaoKuMoveScaleCom")
    moveScaleCom:update(dt)
    local spriteCom = obj.m_spriteCom or obj:getCom("PaoKuBlockSpriteCom")
    spriteCom:update(dt)
    -- 同帧多发子弹的伤害，按节拍逐档应用，避免数字直接跳档
    if obj.drainPendingDamage then
        obj:drainPendingDamage(dt)
    end
end

return PaoKuBlockUpdateCom