local PaoKuSpine = Drequire("game.paoku.CommonCom.PaoKuSpine")
local PaoKuSoldierAppearSpine = class("PaoKuSoldierAppearSpine", PaoKuSpine)
PaoKuSoldierAppearSpine.key_name = "PaoKuSoldierAppearSpine"

function PaoKuSoldierAppearSpine:create(obj, param)
    local spine = PaoKuSoldierAppearSpine.new()
    spine:init(obj, param)
    return spine
end

return PaoKuSoldierAppearSpine