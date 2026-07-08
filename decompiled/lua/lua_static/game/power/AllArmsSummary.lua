local AbstractSummary = Drequire("game.power.AbstractSummary")

local AllArmsSummary = class("AllArmsSummary", AbstractSummary)

function AllArmsSummary:ctor()
    self.super.ctor(self, "All_Arms")
    self.m_data = {}
end

function AllArmsSummary:parseData(tbl)
    
end

function AllArmsSummary:summaryPower(armId, armNum, armValue)
    local data = {}
    table.insert(data, {
        id = armId,
        num = armNum,
        value = armValue
    })
    return self:summary(data)
end

function AllArmsSummary:summary(data)
    return self:_summary(data)
end

return AllArmsSummary