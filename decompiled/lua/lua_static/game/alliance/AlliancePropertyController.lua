--[[
    AlliancePropertyController
    联盟属性总览 Controller
]]

local _instance = nil
local AlliancePropertyController = class("AlliancePropertyController")

function AlliancePropertyController.getInstance()
    if not _instance then
        _instance = AlliancePropertyController.new()
        _instance:initMilitaryConfig()
    end

    return _instance
end

function AlliancePropertyController:purge()
	if _instance then
		_instance = nil
	end
end

function AlliancePropertyController:ctor()
    return self
end

function AlliancePropertyController:initMilitaryConfig()
    local power_military = CCCommonUtilsForLua:getGroupByKey("power_military_alliance")
    self.m_dataMapByProp = {} -- 联盟属性总览 - 按属性加成分类
    self.m_dataMapByType = {} -- 联盟属性总览 - 按属性来源分类（建筑）
    for _, value in pairs(power_military) do
        local lordDetails_id = value.lordDetails_id
        if not self.m_dataMapByProp[lordDetails_id] then
            self.m_dataMapByProp[lordDetails_id] = {data = {}, lordDetails_id = tonumber(lordDetails_id), effort_name = value.effort_name, sum_max = 0, sum_cur = 0}
        end
        value.Max_num = tonumber(value.Max_num)
        self.m_dataMapByProp[lordDetails_id].sum_max = self.m_dataMapByProp[lordDetails_id].sum_max + value.Max_num  -- 每个大类的各自的和
        value.value = 0
        value.Type = tonumber(value.Type)
        value.order = tonumber(value.order) -- 增加属性子项排序
        self.m_dataMapByProp[lordDetails_id].data[value.Type] = value

        local type = value.Type
        if not self.m_dataMapByType[type] then
            self.m_dataMapByType[type] = {data = {}, type = type, type_name = value.Type_name, sum_max = 0, order = value.order}
        end
        self.m_dataMapByType[type].sum_max = value.Max_num  -- 每个大类的各自的和
        self.m_dataMapByType[type].data[value.lordDetails_id] = value
    end
end

function AlliancePropertyController:getOriginData()
    return self.m_originData or {}
end

function AlliancePropertyController:setOriginData(params)
    self.m_originData = params
end

-- 按属性加成分类
function AlliancePropertyController:generateDataByProp()
    if self.m_dataMapByProp == nil or #self.m_dataMapByProp == 0 then
        self:initMilitaryConfig()
    end

    -- 清除原有数据
    for _, value in pairs(self.m_dataMapByProp) do
        -- value.sum_max = 0
        value.sum_cur = 0
        for _, subvalue in pairs(value.data) do
            subvalue.value = 0
        end
    end

    local military_auto_correct = CCCommonUtilsForLua:isFunOpenByKey("military_auto_correct") -- 数据纠错开关
    local originData = self:getOriginData()
    for key, value in pairs(originData) do
        if self.m_dataMapByProp[key] then -- 防止找不到配置报错
            local sum_cur = 0
            for _, subvalue in ipairs(value) do
                local temp_subvalue = self.m_dataMapByProp[key].data[tonumber(subvalue.moduleId)]
                if temp_subvalue then
                    temp_subvalue.value = tonumber(subvalue.value)
                    if military_auto_correct and temp_subvalue.value > temp_subvalue.Max_num then
                        temp_subvalue.value = temp_subvalue.Max_num
                    end
                    sum_cur = sum_cur + temp_subvalue.value
                end
            end
            self.m_dataMapByProp[key].sum_cur = sum_cur
        else
            dump("AlliancePropertyController:generateData cannot find key "..key)
        end
    end

    local dataTable = {}
    for _, value in pairs(self.m_dataMapByProp) do
        local subdataTable = {
            data = {},
            lordDetails_id = value.lordDetails_id,
            effort_name = value.effort_name,
            sum_max = value.sum_max,
            sum_cur = value.sum_cur
        }
        for _, subvalue in pairs(value.data) do
            table.insert(subdataTable.data, subvalue)
        end
        table.sort(subdataTable.data, function (left, right)
            return left.order < right.order
        end)
        table.insert(dataTable, subdataTable)
    end

    table.sort(dataTable, function (left, right)
        return left.lordDetails_id < right.lordDetails_id
    end)

    return dataTable
end

-- 按属性来源分类（建筑）
function AlliancePropertyController:generateDataByBuild()
    if self.m_dataMapByType == nil or #self.m_dataMapByType == 0 then
        self:initMilitaryConfig()
    end

    -- 清除原有数据
    for _, value in pairs(self.m_dataMapByType) do
        for _, subvalue in pairs(value.data) do
            subvalue.value = 0
        end
    end

    local military_auto_correct = CCCommonUtilsForLua:isFunOpenByKey("military_auto_correct") -- 数据纠错开关
    local originData = self:getOriginData()
    for key, value in pairs(originData) do
        for _, subvalue in ipairs(value) do
            local dataByType = self.m_dataMapByType[tonumber(subvalue.moduleId)]
            if dataByType then
                local temp_subvalue = dataByType.data[key]
                if temp_subvalue then
                    temp_subvalue.value = tonumber(subvalue.value)
                    if military_auto_correct and temp_subvalue.value > temp_subvalue.Max_num then
                        temp_subvalue.value = temp_subvalue.Max_num
                    end
                end
            else
                dump("AlliancePropertyController:generateData cannot find key "..key)
            end
        end
    end

    local dataTable = {}
    for _, value in pairs(self.m_dataMapByType) do
        local subdataTable = {
            data = {},
            type = value.type,
            type_name = value.type_name,
            order = value.order
        }
        for _, subvalue in pairs(value.data) do
            table.insert(subdataTable.data, subvalue)
        end
        table.sort(subdataTable.data, function (left, right)
            return tonumber(left.lordDetails_id) < tonumber(right.lordDetails_id)
        end)
        table.insert(dataTable, subdataTable)
    end

    table.sort(dataTable, function (left, right)
        return left.order < right.order
    end)

    return dataTable
end

function AlliancePropertyController:getPropertyInfo()
    local cmd = Drequire("game.alliance.AlliancePropertyCommand").create()
    cmd:send()
end

return AlliancePropertyController