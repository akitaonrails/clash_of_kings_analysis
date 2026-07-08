local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuCollisionBox = class("PaoKuCollisionBox", PaoKuGameObjCom)
PaoKuCollisionBox.key_name = "PaoKuCollisionBox"

function PaoKuCollisionBox:create(obj, param)
    local sprite = PaoKuCollisionBox.new()
    sprite:init(obj, param)
    return sprite
end

function PaoKuCollisionBox:init(obj, param)
    PaoKuCollisionBox.super.init(self, obj, param)
    if not self.m_box then
        self.m_box = cc.LayerColor:create(cc.c4b(36, 62, 104, 176), param.collisionSize.width, param.collisionSize.height)
        self.m_box:ignoreAnchorPointForPosition(false)
        param.parentNode:addChild(self.m_box, -1)
    else
        self.m_box:setContentSize(param.collisionSize)
    end
    self.m_box:setVisible(true)
end

function PaoKuCollisionBox:recycle()
    self.m_box:setVisible(false)
end

function PaoKuCollisionBox:setPosition(pos)
    self.m_box:setPosition(cc.pAdd(pos, self.m_param.collisionOffset))
end

return PaoKuCollisionBox