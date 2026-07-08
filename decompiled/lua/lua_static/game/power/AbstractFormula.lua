function getCalculateFunction(str, data)
	local fun_str = "return function(data) return str_key end"
	fun_str = string.gsub(fun_str, "str_key", str)
    for key, value in pairs(data) do
        fun_str = string.gsub(fun_str, key, "data['" .. key .."']")
    end
    local func, err = loadstring(fun_str)
    if func then
		func = func()
        print("Success loading getCalculateFunction")
    else
        print("Error loading getCalculateFunction: " .. err)
        return
    end
    return func
end

local AbstractFormula = class("AbstractFormula")

function AbstractFormula:ctor(param)
    self.m_param = param
    if param.formula then
        self.m_formula = {
            key = param.formula
        }
    end
    if param.key then
        self.m_key = string.split(param.key, ";") 
    end
end

function AbstractFormula:_calculate(data)
    if self.m_formula and self.m_formula.key ~= "" then
        local temp = {}
        for key, value in pairs(data) do
            if key ~= self.m_param.id then
                temp[key] = value
            end
        end
        local sub_data = data[self.m_param.id]
        if sub_data then
            for key, value in pairs(sub_data) do
                temp[key] = value
            end
        end
        if self.m_formula.func then
            return self.m_formula.func(temp)
        else
            self.m_formula.func = getCalculateFunction(self.m_formula.key, temp)
            if self.m_formula.func then
                return self.m_formula.func(temp)
            end
        end
    else
        local key = ""
        for index, value in ipairs(self.m_key) do
            if data[value] ~= null then
                key = key..data[value]
            else
                key = key..value
            end
            if index < #self.m_key then
                key = key..";"
            end
        end
        local xml_name = "luaxml_".. self.m_param["tableName"]
        if not PowerCtrl[xml_name] then
            PowerCtrl[xml_name] = luaXmlController:getGroupByKey(xml_name)
        end
        if not PowerCtrl[xml_name] then
            return 0
        end
        local xml = PowerCtrl[xml_name]
        local xml_data = xml[key]
        if not xml_data or not xml_data.value then
            Dprint("Error AbstractFormula 查表失败 " .. key)
            return 0
        end
        -- return tonumber(xml_data.value)
        return xml_data.value
    end
    Dprint("Error AbstractFormula 没找到计算方法")
    return 0
end

function AbstractFormula:calculate(array)
    local power = 0
    for index, value in ipairs(array) do
        power = power + self:_calculate(value)
    end
    return power
end

return AbstractFormula

