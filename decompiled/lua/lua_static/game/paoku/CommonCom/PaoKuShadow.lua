local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuShadow = class("PaoKuShadow", PaoKuGameObjCom)
PaoKuShadow.key_name = "PaoKuShadow"

function PaoKuShadow:create(obj, param)
    local sprite = PaoKuShadow.new()
    sprite:init(obj, param)
    return sprite
end

function PaoKuShadow:init(obj, param)
    PaoKuShadow.super.init(self, obj, param)
    if not self.m_shadow then
        self.m_shadow = CCLoadSprite:createSprite(param.shadowName)
        param.parentNode:addChild(self.m_shadow, -1)
    else
        self.m_shadow:setSpriteFrame(CCLoadSprite:call("loadResource", param.shadowName))
    end
    self.m_shadow:setVisible(true)
    if param.shadowScale then
        self.m_shadow:setScale(param.shadowScale)
    end
end

function PaoKuShadow:recycle()
    self.m_shadow:setVisible(false)
end

function PaoKuShadow:setPosition(pos)
    local offset = cc.pMul(self.m_param.shadowOffset, self.m_param.shadowScale)
    self.m_shadow:setPosition(cc.pAdd(pos, offset))
end

function PaoKuShadow:setScale(s)
    self.m_shadow:setScale(self.m_param.shadowScale * s)
end

return PaoKuShadow