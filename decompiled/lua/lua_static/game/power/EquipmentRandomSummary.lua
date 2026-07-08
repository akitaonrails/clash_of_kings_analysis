local AbstractSummary = Drequire("game.power.AbstractSummary")

local EquipmentRandomSummary = class("EquipmentRandomSummary", AbstractSummary)

function EquipmentRandomSummary:ctor()
    self.super.ctor(self, "WithHero_EquipRandom")
    self.m_data = {}
end

function EquipmentRandomSummary:parseData(tbl)
    
end

function EquipmentRandomSummary:summaryPower(val, para)
    local data = {}
    table.insert(data, {
        value = val,
        strengthen_para = para
    })
    return self:summary(data)
end

function EquipmentRandomSummary:summary(data)
    return self:_summary(data)
end

return EquipmentRandomSummary