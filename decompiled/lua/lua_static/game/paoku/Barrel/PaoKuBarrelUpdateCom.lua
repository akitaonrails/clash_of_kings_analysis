local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuBarrelUpdateCom = class("PaoKuBarrelUpdateCom", PaoKuGameObjCom)
PaoKuBarrelUpdateCom.key_name = "PaoKuBarrelUpdateCom"

function PaoKuBarrelUpdateCom:create(obj, param)
    local com = PaoKuBarrelUpdateCom.new()
    com:init(obj, param)
    return com
end

function PaoKuBarrelUpdateCom:init(obj, param)
    PaoKuBarrelUpdateCom.super.init(self, obj, param)
end

function PaoKuBarrelUpdateCom:update(dt)
    local obj = self.m_obj
    -- 缓存的 com 引用由 PaoKuBarrelSystem:addBarrel 末尾 barrel:cacheComRefs() 写入
    local moveToEndCom = obj.m_moveToEndCom or obj:getCom("PaoKuMoveToEndCom")
    moveToEndCom:update(dt)
    local moveScaleCom = obj.m_moveScaleCom or obj:getCom("PaoKuMoveScaleCom")
    moveScaleCom:update(dt)
    local spriteCom = obj.m_spriteCom or obj:getCom("PaoKuBarrelSpriteCom")
    spriteCom:update(dt)
end

return PaoKuBarrelUpdateCom