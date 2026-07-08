local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuBulletUpdateCom = class("PaoKuBulletUpdateCom", PaoKuGameObjCom)
PaoKuBulletUpdateCom.key_name = "PaoKuBulletUpdateCom"

function PaoKuBulletUpdateCom:create(obj, param)
    local com = PaoKuBulletUpdateCom.new()
    com:init(obj, param)
    return com
end

function PaoKuBulletUpdateCom:init(obj, param)
    PaoKuBulletUpdateCom.super.init(self, obj, param)
end

function PaoKuBulletUpdateCom:update(dt)
    local obj = self.m_obj
    -- 优先用 cacheComRefs 里写好的引用；首次 update 时还没缓存则 fallback 拿一次顺便补缓存
    local moveToEndCom = obj.m_moveToEndCom or obj:getCom("PaoKuBulletMoveToEndCom")
    moveToEndCom:update(dt)
    local spriteCom = obj.m_spriteCom or obj:getCom("PaoKuBulletSpriteCom")
    spriteCom:update(dt)
end

return PaoKuBulletUpdateCom