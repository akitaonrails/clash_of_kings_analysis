local PaoKuBarrierNumber = Drequire("game.paoku.CommonCom.PaoKuBarrierNumber")
local PaoKuBlockNumber = class("PaoKuBlockNumber", PaoKuBarrierNumber)
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
PaoKuBlockNumber.key_name = "PaoKuBlockNumber"

function PaoKuBlockNumber:create(obj, param)
    local com = PaoKuBlockNumber.new()
    com:init(obj, param)
    return com
end

function PaoKuBlockNumber:init(obj, param)
    PaoKuBlockNumber.super.init(self, obj, param)
end

function PaoKuBlockNumber:getSpriteNumName()
    if self.m_obj:getHp() < 0 then
        return "Red_"
    end
    return "Blue_"
end

return PaoKuBlockNumber