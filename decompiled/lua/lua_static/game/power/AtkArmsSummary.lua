local AbstractSummary = Drequire("game.power.AbstractSummary")

local AtkArmsSummary = class("AtkArmsSummary", AbstractSummary)

function AtkArmsSummary:ctor()
    self.super.ctor(self, "Atk_Arms")
    self.m_data = {}
end

function AtkArmsSummary:parseData(tbl)
    
end

function AtkArmsSummary:summaryPower(armId, armNum, armValue)
    local data = {}
    table.insert(data, {
        id = armId,
        num = armNum,
        value = armValue
    })
    return self:summary(data)
end

function AtkArmsSummary:summary(data)
    return self:_summary(data)
end

return AtkArmsSummary