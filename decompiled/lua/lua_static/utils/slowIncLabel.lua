-- @Author: tangwen
-- @Date:   2019-06-17 17:29:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-17 18:38:03


--[[
    描述:增长(可负增长)数字的laebl,主要给玩家一个反应时间知道增长的过程
    对外接口:
    create: param1: 实际label, 
            param2: 增长时间
            param3: 增长时的缩放值

    reset: 参数同create

    clean: 停止当前计时
]]

local slowIncLabel = class("utils.slowIncLabel")

function slowIncLabel.create(innerText,ui_ins,timeDuration,scale_delta)
    assert(innerText)
    assert(ui_ins)

    local ret = slowIncLabel.new()
    ret:initWithParam(innerText,ui_ins,timeDuration,scale_delta)
    return ret
end

function slowIncLabel:initWithParam(innerText,ui_ins,timeDuration,scale_delta)
    
    self.m_innerText = innerText
    self.m_ui_ins = ui_ins

    local inner_mt = getmetatable(innerText)
    inner_mt.setStringEx = handler(self, self.setString)
    inner_mt.resetEx = handler(self, self.reset)
    inner_mt.clean = handler(self, self.clean)

    self:reset(timeDuration,scale_delta)
end

function slowIncLabel:setString( str )
    local tn = tonumber(str)
    if tn then
        local old_value = self.m_curValue
        self.m_curValue = tn
        if old_value then
            local delta = self.m_curValue - old_value
            if delta == 0 then
                return
            end

            if not self.m_oriScale then
                self.m_oriScale = self.m_innerText:getScale()
            end

            self.m_innerText:setScale(self.m_oriScale + self.m_scale_delta)
            local time_ct = 0
            self:tryCleanEntry()

            self.m_entryAct = self.m_ui_ins:getScheduler():scheduleScriptFunc(function ( dt )
                time_ct = time_ct + dt
                if time_ct >= self.m_timeDuration then
                    self.m_ui_ins:getScheduler():unscheduleScriptEntry(self.m_entryAct)
                    self.m_entryAct = nil

                    self.m_innerText:setScale(self.m_oriScale)

                    self.m_innerText:setString(str)
                end

                local ds = math.min(delta,delta * time_ct)
                local tv = math.floor( old_value + ds)
                self.m_innerText:setString(tostring(tv))

            end, 0, false)

            return
        end
    end

    self.m_innerText:setString(str)
end

function slowIncLabel:tryCleanEntry(  )
    if self.m_entryAct and self.m_ui_ins then
        self.m_ui_ins:getScheduler():unscheduleScriptEntry(self.m_entryAct)
        self.m_entryAct = nil
    end
end

function slowIncLabel:clean(  )
    self:tryCleanEntry()

    self.m_curValue = nil
end

function slowIncLabel:resetEx( inner,timeDuration,scale_delta )
    self:reset(timeDuration,scale_delta)
end

function slowIncLabel:reset( timeDuration,scale_delta )

    timeDuration = timeDuration or 1
    scale_delta = scale_delta or 0.2

    self.m_timeDuration = timeDuration
    self.m_scale_delta = scale_delta

    self:tryCleanEntry()
end

return slowIncLabel