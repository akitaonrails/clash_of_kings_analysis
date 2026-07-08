local AbstractSummary = Drequire("game.power.AbstractSummary")

local DLSCodeSummary = class("DLSCodeSummary", AbstractSummary)

function DLSCodeSummary:ctor()
    self.super.ctor(self, "WithDragon_DragonSpell")
    self.m_data = {}
end

function DLSCodeSummary:parseData(tbl)
    
end

function DLSCodeSummary:getOneDSLData(pageArr)
    local array = {}
    if pageArr ~= nil then
        for key, pageData in ipairs(pageArr) do
            local wordsArr = pageData["wordsArr"]
            if wordsArr ~= nil then
                for k, v in pairs(wordsArr) do
                    table.insert(array, {
                    words = v.configId,
                    level = v.level
                })
                end
            end
        end
    end
    
	return array
end

function DLSCodeSummary:summaryOneDSL(pageArr)
    local data = self:getOneDSLData(pageArr)
    return self:summary(data)
end

function DLSCodeSummary:summary(data)
    return self:_summary(data)
end

return DLSCodeSummary