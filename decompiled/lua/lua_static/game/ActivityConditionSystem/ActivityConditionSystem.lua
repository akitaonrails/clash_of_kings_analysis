
local ActivityConditionSystem = class("ActivityConditionSystem")

local __instance = nil
function ActivityConditionSystem:getInstance( )
    if __instance == nil then
        __instance = ActivityConditionSystem.new()
    end
    return __instance
end

function ActivityConditionSystem:ctor( )   
    require("game.ActivityConditionSystem.ActivityControllerList")
    self.m_data = {}
    self.m_state = {}
end

function ActivityConditionSystem:purge( )
    __instance = nil
end

--[[********************************************************************************************
 * parseActivityData -- 根据服务器下发活动数据初始化self.m_data                                    *
 *                      self.m_state初始化时都为true                          *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       data: 服务器下发活动数据信息                           *
 *                                                                                             *
 *=============================================================================================]]
function ActivityConditionSystem:parseActivityData(dict)
    local sysActivityData = dict:objectForKey("system_activity_data")
    if sysActivityData then
        local data = dictToLuaTable(sysActivityData)
        if data and data.arr and next(data.arr) then
            self.m_data["BPScore"] = data.arr[1].score
        end
    end
end


--[[********************************************************************************************
 * updateActData -- 每当数据更新时，调用该接口，重新检测活动是否开启状态，若开启调用对应子活动开启接口       *
 *                  同时更新self.m_state 维护各活动开启状态                                        *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       key: 对应数据更新属性字段，如BPScore, stepNum等
         value: 更新行为数据具体值                                                                *
 *                                                                                             *
 *=============================================================================================]]
function ActivityConditionSystem:updateActData(key, value)
    self.m_data[key] = value

    for actId, v in pairs(ActivityControllerList) do
        if self:checkOpen(key, actId) and self.m_state[actId] == false then
            local ctrl = require(v.file)
            if ctrl.getInstance() then
                ctrl = ctrl.getInstance()
            end
            if ctrl then
                ctrl[v.checkOpenFunc]()
            end
        end
    end
end

--[[********************************************************************************************
 * checkOpen -- 检测活动是否开启                                                                  *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       opStr: 对应检测开启条件，如BPScore， stepNum等
         actId: 检测活动的id                                                                     *
 *                                                                                             *
 *=============================================================================================]]
function ActivityConditionSystem:checkOpen(opStr, actId)
    if not self.m_state then
        return true
    end
    local data = ActivityControllerList[actId]
    local config = luaXmlController:getGroupByKey("luaxml_spring_festival_actCondition")
    if not config then
        return true
    end
    for k, v in pairs(config) do
        if actId == v.activity_id then
            for key, value in pairs(v) do
                if opStr == key then
                    local checkTbl = string.split(value, ",")  
                    local checkValue = checkTbl[1]  
                    local checkOp = checkTbl[2]
                    if checkOp == "1" and self.m_data[opStr] and tonumber(self.m_data[opStr]) < tonumber(checkValue) then
                        self.m_state[actId] = false
                        return false
                    elseif checkOp == "-1" and self.m_data[opStr] and tonumber(self.m_data[opStr]) > tonumber(checkValue) then
                        self.m_state[actId] = false
                        return false
                    elseif checkOp == "0" and self.m_data[opStr] and tonumber(self.m_data[opStr]) ~= tonumber(checkValue) then
                        self.m_state[actId] = false
                        return false
                    end
                end
            end
            self.m_state[actId] = true
            return true
        end
    end
    self.m_state[actId] = true
    return true
end

function ActivityConditionSystem:getData()
    local data = {data=self.m_data, state = self.m_state}
    return data
end

return ActivityConditionSystem
