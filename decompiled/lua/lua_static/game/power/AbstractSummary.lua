local AbstractSummary = class("AbstractSummary")

function AbstractSummary:ctor(summaryId)
    self.m_summaryId = summaryId
end

function AbstractSummary:summary(data)
    return self:_summary(data)
end

function AbstractSummary:_summary(data)
    if not PowerCtrl:getInstance().xml_map then
        PowerCtrl:getInstance().xml_map = {}
    end
    local xml_data = PowerCtrl:getInstance().xml_map[self.m_summaryId]
    if not xml_data then
        local summary_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", self.m_summaryId, "formulaIds")
        if summary_data == "" then
            PowerCtrl:getInstance().xml_map[self.m_summaryId] = ""
            return 0
        end
        xml_data = {}
        local summary_data_ids = string.split(summary_data, ";") 
        xml_data.ids = summary_data_ids
        for index, value in ipairs(summary_data_ids) do 
            local temp_summary_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", value, "formulaIds")
            if temp_summary_data ~= "" then
                xml_data[value] = temp_summary_data
            else
                xml_data[value] = ""
                xml_data[value .. "_data"] = {}
                xml_data[value .. "_data"].temp_formula_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_formula", value, "key") 
                xml_data[value .. "_data"].table_name = CCCommonUtilsForLua:call("getPropByIdGroup", "power_formula", value, "tableName") 
                xml_data[value .. "_data"].formula = CCCommonUtilsForLua:call("getPropByIdGroup", "power_formula", value, "formula") 
            end
        end
        PowerCtrl:getInstance().xml_map[self.m_summaryId] = xml_data
    end

    if xml_data == "" then
        return 0
    end
    local power = 0
    local summary_data_ids = xml_data.ids
    for index, value in ipairs(summary_data_ids) do
        local temp_summary_data = xml_data[value]
        if temp_summary_data ~= "" then
            local temp_summary = PowerCtrl:getInstance():getSummary(value)
            power = power + temp_summary:summary(data)
        else
            local temp_data = xml_data[value .. "_data"]
            local temp_formula_data = temp_data.temp_formula_data
            local table_name = temp_data.table_name
            local formula = temp_data.formula
            if temp_formula_data ~= "" or formula ~= "" then
                local temp_formula = PowerCtrl:getInstance():getFormula(value, {
                    tableName = table_name,
                    key = temp_formula_data,
                    formula = formula,
                    id = value
                })
                power = power + temp_formula:calculate(data)
            end
        end
    end
    return power
end

return AbstractSummary

