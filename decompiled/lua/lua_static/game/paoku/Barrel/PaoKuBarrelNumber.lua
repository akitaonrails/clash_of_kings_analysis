local PaoKuBarrierNumber = Drequire("game.paoku.CommonCom.PaoKuBarrierNumber")
local PaoKuBarrelNumber = class("PaoKuBarrelNumber", PaoKuBarrierNumber)
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
PaoKuBarrelNumber.key_name = "PaoKuBarrelNumber"

function PaoKuBarrelNumber:create(obj, param)
    local com = PaoKuBarrelNumber.new()
    com:init(obj, param)
    return com
end

function PaoKuBarrelNumber:init(obj, param)
    PaoKuBarrelNumber.super.init(self, obj, param)
end

function PaoKuBarrelNumber:getSpriteNumName()
    return "Black_"
end

return PaoKuBarrelNumber