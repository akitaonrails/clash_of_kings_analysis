local AbstractSummary = Drequire("game.power.AbstractSummary")

local EquipmentSuitSummary = class("EquipmentSuitSummary", AbstractSummary)

function EquipmentSuitSummary:ctor()
    self.super.ctor(self, "WithEquip_Suit")
    self.m_data = {}
end

function EquipmentSuitSummary:parseData(tbl)
    
end

function EquipmentSuitSummary:summaryPower(suitId)
    local data = {}
    table.insert(data, {
        id = suitId
    })
    return self:summary(data)
end

function EquipmentSuitSummary:summary(data)
    return self:_summary(data)
end

return EquipmentSuitSummary