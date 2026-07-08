function compareEqual(a, b)
    return atoi(a) == atoi(b)
end
function compareUnEqual(a, b)
    return atoi(a) ~= atoi(b)
end
function getValueFromXml(data, model)
    local value = CCCommonUtilsForLua:call("getPropByIdGroup", model.m_ctrl.m_xml, data.id, model.m_key)
    return string.split(value,";")
end
function getValueFromData(data, model)
    return {data[model.m_key]}
end
function getValueFromLuaXml(data, model)
    local value = luaXmlController:getPropByIdGroup(model.m_ctrl.m_xml, data.config.id, model.m_key)
    return string.split(value,";")
end

local OwnerFilter = class("OwnerFilter")

function getValueFun(value)
    if type(value) == "function" then
        return value
    end
    if atoi(value) == Filter_GetValueType.FromXML then
        return getValueFromXml
    elseif atoi(value) == Filter_GetValueType.FromData then
        return  getValueFromData
    elseif atoi(value) == Filter_GetValueType.FromLuaXML then
        return  getValueFromLuaXml
    end
end
function getCompareFun(value)
    if type(value) == "function" then
        return value
    end
    if atoi(value) == Filter_ConditionType.Equal then
        return compareEqual
    elseif atoi(value) == Filter_ConditionType.UnEqual then
        return compareUnEqual
    end
end
function OwnerFilter:filter(dataArray, modelArray)
    local temp = {}
    for i, v in pairs(dataArray) do
        local isAdd = true
        for i2, v2 in ipairs(modelArray) do
            isAdd = isAdd and self:compare(v, v2)
            if not isAdd then
                break
            end
        end
        if isAdd then
            table.insert(temp, v)
        end
    end
    return temp
end
function OwnerFilter:compare(data, model)
    local array = model:getSelectArray()
    local funValue = getValueFun(model.getValueFunType)
    local funCompare = getCompareFun(model.compareFunType)
    local contain = false
    for i,v in ipairs(array) do
        local values = funValue(data, model)
        for i2, v2 in ipairs(values) do
            if funCompare(v.value, v2) then
                contain = true
                break
            end
        end
        if contain then
            break
        end
    end
    return contain
end


local FilterModel = class("FilterModel")
function FilterModel:init(ctrl)
    self.m_ctrl = ctrl
    self.enable = true
end
function FilterModel:initWithXmlData(ctrl, data)
    self:init(ctrl)
    self.m_key = data.key
    self.key_des = data.key_des
    self.compare_data = string.split(data.compare_data,";")
    self.compare_data_des = string.split(data.compare_data_des,";")
    self.title = data.title
    self.m_showAll = data.showAll
    self.m_selectCount = 0

    local array = {}
    for i,v in ipairs(self.compare_data) do
        local temp = self:createValueData(self)
        temp.value = v
        temp.des_key = self.compare_data_des[i]
        self.m_selectCount = self.m_selectCount + 1
        table.insert(array, temp)
    end
    self.m_values = array
    self.m_count = self.m_selectCount

    self.getValueFunType = data.compare_type
    self.compareFunType = Filter_GetValueType.FromXML
end
function FilterModel:initWithData(ctrl, data)
    self:init(ctrl)
    self.m_key = data.key
    self.hide = data.hide
    self.enable = data.enable
    self.tag = data.tag
    self.title = data.title
    self.iconNode = data.iconNode
    self.m_showAll = data.showAll
    self.m_selectCount = 0

    if data.value then
        local array = {}
        for i, v in ipairs(data.value) do
            local temp = self:createValueData(self)
            temp.value = v
            if data.iconNode and data.iconNode[i] then
                temp.iconNode = data.iconNode[i]
            end
            self.m_selectCount = self.m_selectCount + 1
            table.insert(array, temp)
        end
        self.m_values = array
        self.m_count = self.m_selectCount
    end

    self.getValueFunType = data.getValue
    self.compareFunType = data.compare
end
function FilterModel:createValueData(model)
    local data = {
        lock = false,
        select = true,
        model = model,
    }
    data.setSelect = function(valueData, select)
        valueData.select = select
        valueData.model:setValueChange(valueData)
    end
    return data
end
function FilterModel:getSelectArray()
    local array = {}
    for i,v in ipairs(self.m_values) do
        if v.select then
            table.insert(array, v)
        end
    end
    return array
end
function FilterModel:setValueSelect(value)
    local funCompare = getCompareFun(self.compareFunType)
    for i, v in ipairs(self.m_values) do
        v.select = funCompare(v.value, value)
    end
end
function FilterModel:getAllValueSelectStr()
    local str = self.m_key..";"
    for i, v in ipairs(self.m_values) do
        if i ~= 1 then
            str = str .. "|"
        end
        str = str .. (v.select and "1" or "0")
    end
    return str
end
function FilterModel:setAllValueSelectByStr(str)
    local array = string.split(str,"|")
    if #array ~= #self.m_values then
        return
    end
    for i, v in ipairs(array) do
        self.m_values[i].select = v == "1"
    end
end
function FilterModel:isAllSelect()
    local isAllSelect = true
    for i, v in ipairs(self.m_values) do
        if not v.select then
            isAllSelect = false
            break
        end
    end
    return isAllSelect
end
function FilterModel:isAllNoSelect()
    local isAllNoSelect = true
    for i, v in ipairs(self.m_values) do
        if v.select then
            isAllNoSelect = false
            break
        end
    end
    return isAllNoSelect
end
function FilterModel:setValueChange(data)
    self:checkSelectCount(data)
    self.m_ctrl:refreshAllSelect(data)
    CCSafeNotificationCenter:postNotification("FilterModel:onValueSelectChange")
end
function FilterModel:checkSelectCount(data)
    if not data.select then
        self.m_count = self.m_count - 1
    else
        self.m_count = self.m_count + 1
    end
end
function FilterModel:isAll()
    return self.m_count == self.m_selectCount
end
function FilterModel:setAll(isAll)
    self:setModelAllSelect(isAll)
    for i2, v2 in ipairs(self.m_values) do
        v2.select = isAll
    end
    self.m_ctrl:setModelAllSelect(self, isAll)
    CCSafeNotificationCenter:postNotification("FilterModel:onModelSelectChange")
end
function FilterModel:setModelAllSelect(isAll)
    if isAll then
        self.m_count = self.m_selectCount
    else
        self.m_count = 0
    end
end
function FilterModel:setSelectCount(count)
    self.m_count = count
end

local FilterModelCtrl = class("FilterModelCtrl")
function FilterModelCtrl:getModels()
    return self.m_models
end
function FilterModelCtrl:refreshAllSelect(data)
    if not data.select then
        self.m_count = self.m_count - 1
    else
        self.m_count = self.m_count + 1
    end
end
function FilterModelCtrl:setAll(isAll)
    if isAll then
        self.m_count = self.m_totalCount
    else
        self.m_count = 0
    end
    for i, v in ipairs(self.m_models) do
        if not v.hide then
            for i2, v2 in ipairs(v.m_values) do
                v2.select = isAll
            end
        end
        v:setModelAllSelect(isAll)
    end
    CCSafeNotificationCenter:postNotification("FilterModelCtrl:onModelCtrlSelectChange")
end
function FilterModelCtrl:isAll()
    return self.m_count == self.m_totalCount
end
function FilterModelCtrl:addModel(model)
    if not self.m_models then
        self.m_models = {}
    end
    table.insert(self.m_models, model)
end
function FilterModelCtrl:addModelByData(data)
    local model = FilterModel.new() 
    model:initWithData(self, data)
    self:addModel(model)
end
function FilterModelCtrl:getModelByTag(tag)
    for i, v in ipairs(self.m_models) do
        if v.tag == tag then
            return v
        end
    end
end
function FilterModelCtrl:setXmlMode(key)
    local data = CCCommonUtilsForLua:getGroupByKey(key)
    -- 排序处理
    local xmlData = {}
    for key, v in pairs(data) do
        table.insert(xmlData,v)
    end
    self:initXmlModel(xmlData)
end

function FilterModelCtrl:initXmlModel(xmlData)
    table.sort(xmlData, function(d1, d2)    
        return tonumber(d1.id) < tonumber(d2.id)   
    end)
    -- 设置model
    for i, v in pairs(xmlData) do
        if v.xml then
            self.m_xml = v.xml
        end
        local model = FilterModel.new()
        model:initWithXmlData(self, v)
        self:addModel(model)
    end
    if not self.m_models then
        self.m_models = {}
    end
    self:setTotalCount()
end

function FilterModelCtrl:setTotalCount()
    self.m_count = 0
    for i, v in ipairs(self.m_models) do
        if not v.hide then
            self.m_count = self.m_count + v.m_selectCount
        end
    end
    self.m_totalCount = self.m_count
end
function FilterModelCtrl:getAllModelSelectStr()
    local str = ""
    for i, v in ipairs(self.m_models) do
        if i ~= 1 then
            str = str .. "&"
        end
        str = str .. v:getAllValueSelectStr()
    end
    return str
end
function FilterModelCtrl:setAllModelSelectByStr(str)
    local tbl = string.split(str,"&")
    local map = {}
    for i, v in ipairs(tbl) do
        local temp = string.split(v,";")
        map[temp[1]] = temp[2]
    end
    for i, v in ipairs(self.m_models) do
        local temp = map[v.m_key]
        if temp then
            v:setAllValueSelectByStr(temp)
        end
    end
    self:checkAllSelect()
end
function FilterModelCtrl:checkAllSelect()
    local count = 0
    for i, v in ipairs(self.m_models) do
        local model_count = 0
        for i2,v2 in ipairs(v.m_values) do
            if v2.select then
                model_count = model_count + 1
            end
        end
        v:setSelectCount(model_count)
        count = model_count + count
    end
    self.m_count = count
    CCSafeNotificationCenter:postNotification("FilterModel:onModelSelectChange")
end
function FilterModelCtrl:saveSelect(key)
    local str = self:getAllModelSelectStr()
    cc.UserDefault:getInstance():setStringForKey(key, str)
    cc.UserDefault:getInstance():flush()
end
function FilterModelCtrl:loadSelect(key)
    local str = cc.UserDefault:getInstance():getStringForKey(key, "")
    if str == "" then
        return
    end
    self:setAllModelSelectByStr(str)
end
function FilterModelCtrl:createFilter()
    return OwnerFilter.new()
end
function FilterModelCtrl:filter(data)
    if not self.m_filter then
        self.m_filter = self:createFilter()
    end
    local array = {}
    local models = self:getModels()
    for i,v in ipairs(models) do
        if not v:isAllNoSelect() then
            table.insert(array, v)
        end
    end
    return self.m_filter:filter(data, array)
end
function FilterModelCtrl:setModelAllSelect(model, isAll)
    self.m_count = 0
    for i, v in ipairs(self.m_models) do
        if not v.hide then
            for i2,v2 in ipairs(v.m_values) do
                if v2.select then
                    self.m_count = self.m_count + 1
                end
            end
        end
    end
end

return {
    OwnerFilter = OwnerFilter,
    FilterModelCtrl = FilterModelCtrl,
    FilterModel = FilterModel
}