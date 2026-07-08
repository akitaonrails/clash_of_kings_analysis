local PaoKuSoldierFireSprite = Drequire("game.paoku.Player.PaoKuSoldierFireSprite")
local PaoKuSoldierFireDownSprite = class("PaoKuSoldierFireDownSprite", PaoKuSoldierFireSprite)
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
PaoKuSoldierFireDownSprite.key_name = "PaoKuSoldierFireDownSprite"

function PaoKuSoldierFireDownSprite:create(obj, param)
    local com = PaoKuSoldierFireDownSprite.new()
    com:init(obj, param)
    return com
end

function PaoKuSoldierFireDownSprite:init(obj, param)
    PaoKuSoldierFireSprite.super.init(self, obj, param)
    self.m_sprite:setZOrder(-1)
    self.m_sprite:setVisible(false)
end

return PaoKuSoldierFireDownSprite