local SingleLinkedList = require("game.paoku.CommonUtil.SingleLinkedList")

local PaoKuNumberSystem = class("PaoKuNumberSystem")

function PaoKuNumberSystem:create(ctrl)
    local com = PaoKuNumberSystem.new()
    com:init(ctrl)
    return com
end

function PaoKuNumberSystem:init(ctrl)
    self.m_ctrl = ctrl
    self.m_cachMap = {}
end

function PaoKuNumberSystem:showNumber(value, pos, isCrit, isPlayer)
    local layer = self.m_ctrl:getView():getNumberLayer()
    local node = nil
    if #self.m_cachMap > 0 then
        node = table.remove(self.m_cachMap, #self.m_cachMap)
        node:init(value, layer, isCrit, isPlayer)
    else
        node = Drequire("game.paoku.Number.PaoKuNumber"):create(self, value, layer, isCrit, isPlayer)
    end
    node:setPosition(pos)
    node:show(pos)
end

function PaoKuNumberSystem:recycle(node)
    table.insert(self.m_cachMap, node)
end

return PaoKuNumberSystem