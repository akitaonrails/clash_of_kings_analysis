local AbstractSummary = Drequire("game.power.AbstractSummary")

local EquipmentBaseSummary = class("EquipmentBaseSummary", AbstractSummary)

function EquipmentBaseSummary:ctor()
    self.super.ctor(self, "WithHero_EquipBase")
    self.m_data = {}
end

function EquipmentBaseSummary:parseData(tbl)
    
end

function EquipmentBaseSummary:summaryPower(equipId)
    local data = {}
    table.insert(data, {
        id = equipId
    })
    return self:summary(data)
end

function EquipmentBaseSummary:summary(data)
    return self:_summary(data)
end

return EquipmentBaseSummary