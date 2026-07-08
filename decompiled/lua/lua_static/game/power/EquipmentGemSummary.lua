local AbstractSummary = Drequire("game.power.AbstractSummary")

local EquipmentGemSummary = class("EquipmentGemSummary", AbstractSummary)

function EquipmentGemSummary:ctor()
    self.super.ctor(self, "WithEquip_Gem")
    self.m_data = {}
end

function EquipmentGemSummary:parseData(tbl)
    
end

function EquipmentGemSummary:summaryPower(gType, gSubType, gColor, gLevel)
    local data = {}
    table.insert(data, {
        type = gType,
        subtype = gSubType,
        color = gColor,
        level = gLevel
    })
    return self:summary(data)
end

function EquipmentGemSummary:summary(data)
    return self:_summary(data)
end

return EquipmentGemSummary