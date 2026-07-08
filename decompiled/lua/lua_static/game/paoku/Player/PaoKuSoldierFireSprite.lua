local PaoKuSprite = Drequire("game.paoku.CommonCom.PaoKuSprite")
local PaoKuSoldierFireSprite = class("PaoKuSoldierFireSprite", PaoKuSprite)
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
PaoKuSoldierFireSprite.key_name = "PaoKuSoldierFireSprite"

function PaoKuSoldierFireSprite:create(obj, param)
    local com = PaoKuSoldierFireSprite.new()
    com:init(obj, param)
    return com
end

function PaoKuSoldierFireSprite:init(obj, param)
    PaoKuSprite.super.init(self, obj, param)
    if not self.m_sprite then
        self.m_sprite = CCLoadSprite:createSprite("bullet2_attack_0.png")
        param.parentNode:addChild(self.m_sprite)
    else
        -- self.m_sprite:setSpriteFrame(CCLoadSprite:call("loadResource", param.fireName))
    end
    self.m_sprite:setVisible(false)
end

return PaoKuSoldierFireSprite