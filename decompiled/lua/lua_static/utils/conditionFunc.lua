-- @Author: tangwen
-- @Desc:   所有条件都满足才会触发的函数(使用node轮询)
-- @Note:   None

local superClass = require("utils.conditionFuncCommon")
local conditionFunc = class("conditionFunc",superClass,cc.Node)
utils.conditionFunc = conditionFunc

function conditionFunc:startCall( call_func,poll_func )
    if self:getActionByTag(self.m_call_act_tag) then
        self:stopActionByTag(self.m_call_act_tag)
    end

    self.m_polling = true

    local t_act = cc.RepeatForever:create(cc.Sequence:create(cc.CallFunc:create(function (  )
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
    end),cc.DelayTime:create(self.m_check_interval)))
    t_act:setTag(self.m_call_act_tag)
    self:runAction(t_act)
end

function conditionFunc:reset(  )
    for i,v in ipairs(self.m_condition_flags or {}) do
        self.m_condition_flags[i] = false
    end

    if self:getActionByTag(self.m_call_act_tag) then
        self:stopActionByTag(self.m_call_act_tag)
    end
end

return conditionFunc