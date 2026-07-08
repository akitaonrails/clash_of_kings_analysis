local PaoKuSpine = Drequire("game.paoku.CommonCom.PaoKuSpine")
local PaoKuLevelUpDownSpine = class("PaoKuLevelUpDownSpine", PaoKuSpine)
PaoKuLevelUpDownSpine.key_name = "PaoKuLevelUpDownSpine"

function PaoKuLevelUpDownSpine:create(obj, param)
    local spine = PaoKuLevelUpDownSpine.new()
    spine:init(obj, param)
    return spine
end

return PaoKuLevelUpDownSpine