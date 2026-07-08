local PaoKuSprite = Drequire("game.paoku.CommonCom.PaoKuSprite")
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuBarrelExplodeSprite = class("PaoKuBarrelExplodeSprite", PaoKuSprite)
PaoKuBarrelExplodeSprite.key_name = "PaoKuBarrelExplodeSprite"

function PaoKuBarrelExplodeSprite:create(obj, param)
    local com = PaoKuBarrelExplodeSprite.new()
    com:init(obj, param)
    return com
end

function PaoKuBarrelExplodeSprite:init(obj, param)
    PaoKuSprite.super.init(self, obj, param)
    if not self.m_sprite then
        self.m_sprite = CCLoadSprite:createSprite(param.explodeName)
        param.parentNode:addChild(self.m_sprite)
    else
        self.m_sprite:setSpriteFrame(CCLoadSprite:call("loadResource", param.explodeName))
    end
end

function PaoKuBarrelExplodeSprite:setScale(num)
    self.m_sprite:setScale(num * self.m_obj:getConfigType("explodeScale"))
end

return PaoKuBarrelExplodeSprite