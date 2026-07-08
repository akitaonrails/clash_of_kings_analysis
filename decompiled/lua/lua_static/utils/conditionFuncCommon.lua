-- @Author: tangwen
-- @Desc:   所有条件都满足才会触发的函数(使用shceduler轮询)
-- @Note:   None

local conditionFuncCommon = class("conditionFuncCommon")
utils.conditionFuncCommon = conditionFuncCommon

function conditionFuncCommon:ctor( condition_flags, check_interval )
    condition_flags = condition_flags or {false}
    self.m_maxLen = #condition_flags
    self.m_condition_flags = condition_flags
    self.m_check_interval = check_interval or 0.5
    self.m_call_act_tag = 1
    self.m_timeOut = 20
end

function conditionFuncCommon:setConditionSlot( slotIdx )
    slotIdx = slotIdx or 1
    self.m_condition_flags[math.numInRange(slotIdx,1,self.m_maxLen)] = true
end

function conditionFuncCommon:unSetConditionSlot( slotIdx )
    slotIdx = slotIdx or 1
    self.m_condition_flags[math.numInRange(slotIdx,1,self.m_maxLen)] = false
end

function conditionFuncCommon:isInPolling(  )
    return self.m_polling
end

function conditionFuncCommon:startCall( call_func,poll_func )
    local scheduler = cc.Director:getInstance():getScheduler()
    if self.m_scheduleEntry then
        scheduler:unscheduleScriptEntry(self.m_scheduleEntry)
        self.m_scheduleEntry = nil
    end

    self.m_polling = true

    local tmpEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc( function (  )
        if poll_func then
            poll_func()
        end

        if self:isAllConditionOk() then
            self.m_polling = false
            local had_clean_up = false
            if call_func then
                had_clean_up = call_func()
            end
            if not had_clean_up then
                self:reset()
            end
        end
    end , self.m_check_interval, false)
    self.m_scheduleEntry = tmpEntry
end

function conditionFuncCommon:isAllConditionOk(  )
    for _,v in ipairs(self.m_condition_flags) do
        if not v then
            return false
        end
    end
    return true
end

function conditionFuncCommon:reset(  )
    for i,v in ipairs(self.m_condition_flags or {}) do
        self.m_condition_flags[i] = false
    end

    if self.m_scheduleEntry then
        local scheduler = cc.Director:getInstance():getScheduler()
        scheduler:unscheduleScriptEntry(self.m_scheduleEntry)
        self.m_scheduleEntry = nil
    end
end

return conditionFuncCommon