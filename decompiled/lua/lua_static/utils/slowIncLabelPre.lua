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

local slowIncLabelPre = class("utils.slowIncLabelPre")

function slowIncLabelPre.create(innerText,ui_ins,timeDuration,scale_delta,prefix, m_oldValue)
    assert(innerText)
    assert(ui_ins)

    local ret = slowIncLabelPre.new()
    ret:initWithParam(innerText,ui_ins,timeDuration,scale_delta,prefix, m_oldValue)
    return ret
end

function slowIncLabelPre:initWithParam(innerText,ui_ins,timeDuration,scale_delta,prefix, m_oldValue)
    
    self.m_innerText = innerText
    self.m_ui_ins = ui_ins

    local inner_mt = getmetatable(innerText)
    inner_mt.setStringEx = handler(self, self.setString)
    inner_mt.resetEx = handler(self, self.reset)
    inner_mt.clean = handler(self, self.clean)

    self:reset(timeDuration,scale_delta,prefix, m_oldValue)
end

function slowIncLabelPre:setString( str )
    local tn = tonumber(str)
    if tn then
        local old_value = self.m_oldValue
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
                    self.m_innerText:setString(self.m_prefix..str)
                    return
                end

                local ds = math.min(delta,delta * time_ct)
                local tv = math.floor( old_value + ds)
                self.m_innerText:setString(self.m_prefix.. tostring(tv))
            end, 0, false)

            return
        end
    end
    self.m_innerText:setString(self.m_prefix.. str)
end

function slowIncLabelPre:tryCleanEntry(  )
    if self.m_entryAct and self.m_ui_ins then
        self.m_ui_ins:getScheduler():unscheduleScriptEntry(self.m_entryAct)
        self.m_entryAct = nil
    end
end

function slowIncLabelPre:clean(  )
    self:tryCleanEntry()

    self.m_curValue = nil
    self.m_oldValue = nil
end

function slowIncLabelPre:resetEx( inner,timeDuration,scale_delta ,prefix,m_oldValue)
    self:reset(timeDuration,scale_delta,prefix,m_oldValue)
end

function slowIncLabelPre:reset( timeDuration,scale_delta,prefix, m_oldValue )

    timeDuration = timeDuration or 1
    scale_delta = scale_delta or 0.2
    prefix = prefix or ""

    self.m_timeDuration = timeDuration
    self.m_scale_delta = scale_delta
    self.m_prefix = prefix
    self.m_oldValue = m_oldValue
    
    self:tryCleanEntry()
end

return slowIncLabelPre