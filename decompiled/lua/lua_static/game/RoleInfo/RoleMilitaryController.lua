

local _instance = nil
local RoleMilitaryController = class("RoleMilitaryController")
RoleMilitaryController.__index = RoleMilitaryController

function RoleMilitaryController.getInstance()
    if not _instance then
        _instance = RoleMilitaryController.new()
        _instance:initMilitaryConfig()
    end

    return _instance
end

function RoleMilitaryController:purge()
	if _instance then
		_instance = nil
	end
end

function RoleMilitaryController:ctor()
    return self
end

function RoleMilitaryController:initMilitaryConfig()
    local power_military = CCCommonUtilsForLua:getGroupByKey("power_military")
    self.m_dataMap = {}
    for _, value in pairs(power_military) do
        local lordDetails_id = value.lordDetails_id
        if not self.m_dataMap[lordDetails_id] then
            self.m_dataMap[lordDetails_id] = {data = {}, lordDetails_id = tonumber(lordDetails_id), effort_name=value["effort_name"], sum_max = 0, sum_cur = 0}
        end
        value.Max_num = tonumber(value.Max_num)
        self.m_dataMap[lordDetails_id].sum_max = self.m_dataMap[lordDetails_id].sum_max + value.Max_num  -- 每个大类的各自的和
        value.value = 0
        value.Type = tonumber(value.Type)
        value.order = tonumber(value.order) -- 增加属性子项排序
        self.m_dataMap[lordDetails_id].data[value.Type] = value
    end
end

function RoleMilitaryController:generateData(params)
    if self.m_dataMap == nil or #self.m_dataMap == 0 then
        self:initMilitaryConfig()
    end

    -- 清除原有数据
    for _, value in pairs(self.m_dataMap) do
        -- value.sum_max = 0
        value.sum_cur = 0
        for _, subvalue in pairs(value.data) do
            subvalue.value = 0
        end
    end

    local military_auto_correct = CCCommonUtilsForLua:isFunOpenByKey("military_auto_correct") -- 数据纠错开关
    for key, value in pairs(params or {}) do
        if self.m_dataMap[key] then -- 防止找不到配置报错
            local sum_cur = 0
            for _, subvalue in ipairs(value) do
                local temp_subvalue = self.m_dataMap[key].data[tonumber(subvalue.moduleId)]
                if temp_subvalue then
                    temp_subvalue.value = tonumber(subvalue.value)
                    if military_auto_correct and temp_subvalue.value > temp_subvalue.Max_num then
                        temp_subvalue.value = temp_subvalue.Max_num
                    end
                    sum_cur = sum_cur + temp_subvalue.value
                end
            end
            self.m_dataMap[key].sum_cur = sum_cur
        else
            dump("RoleMilitaryController:generateData cannot find key "..key)
        end
    end

    local dataTable = {}
    for _, value in pairs(self.m_dataMap) do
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

function RoleMilitaryController:generateSimpleData(params)
    -- 清除原有数据
    for _, value in pairs(self.m_dataMap) do
        -- value.sum_max = 0
        value.sum_cur = 0
        for _, subvalue in pairs(value.data) do
            subvalue.value = 0
        end
    end

    local military_auto_correct = CCCommonUtilsForLua:isFunOpenByKey("military_auto_correct") -- 数据纠错开关
    for key, value in pairs(params or {}) do
        local sum_cur = 0
        for _, subvalue in ipairs(value) do
            local temp_subvalue = self.m_dataMap[key].data[tonumber(subvalue.moduleId)]
            if temp_subvalue then
                temp_subvalue.value = tonumber(subvalue.value)
                if military_auto_correct and temp_subvalue.value > temp_subvalue.Max_num then
                    temp_subvalue.value = temp_subvalue.Max_num
                end
                sum_cur = sum_cur + temp_subvalue.value
            end
        end
        self.m_dataMap[key].sum_cur = sum_cur
    end

    local dataTable = {}
    for _, value in pairs(self.m_dataMap) do
        local subdataTable = {
            -- data = {},
            lordDetails_id = value.lordDetails_id,
            effort_name = value.effort_name,
            sum_max = value.sum_max,
            sum_cur = value.sum_cur
        }
        -- for _, subvalue in pairs(value.data) do
        --     table.insert(subdataTable.data, subvalue)
        -- end
        -- table.sort(subdataTable.data, function (left, right)
        --     return left.Type < right.Type
        -- end)
        table.insert(dataTable, subdataTable)
    end

    table.sort(dataTable, function (left, right)
        return left.lordDetails_id < right.lordDetails_id
    end)

    return dataTable
end

function RoleMilitaryController:getMilitaryInfo(params)
    local cmd = Drequire("game.command.RoleMilitaryInfoCommand").create(params)
    cmd:send()
end

return RoleMilitaryController