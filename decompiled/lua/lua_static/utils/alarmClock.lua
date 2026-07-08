-- @Author: tangwen
-- @Desc:   定时闹钟
-- @Note:   None

local alarmClock = class("alarmClock")
utils.alarmClock = alarmClock

function alarmClock:ctor( ui_node,duration,call_back )
    local end_st = utils.timeNow(  ) + duration
    local act_tag = 217
    local act = cc.RepeatForever:create(cc.Sequence:create(cc.CallFunc:create(function (  )
        local now_st = utils.timeNow(  )
        if end_st <= now_st then
            ui_node:stopActionByTag(act_tag)
            if call_back then
                call_back()
            end
        end
    end),cc.DelayTime:create(1)))
    act:setTag(act_tag)
    ui_node:runAction(act)
end

return alarmClock