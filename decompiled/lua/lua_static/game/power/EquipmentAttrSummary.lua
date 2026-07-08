local AbstractSummary = Drequire("game.power.AbstractSummary")

local EquipmentAttrSummary = class("EquipmentAttrSummary", AbstractSummary)

function EquipmentAttrSummary:ctor()
    self.super.ctor(self, "WithHero_EquipAttr")
    self.m_data = {}
end

function EquipmentAttrSummary:parseData(tbl)
    
end

function EquipmentAttrSummary:summaryPower(attId, attLevel)
    local data = {}
    table.insert(data, {
        attribute_id = attId,
        attribute_level = attLevel
    })
    return self:summary(data)
end

function EquipmentAttrSummary:summary(data)
    return self:_summary(data)
end

return EquipmentAttrSummary