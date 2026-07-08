-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-29 18:13:38

--[[
    描述:对计时label的封装
    对外接口:
    create: param1: 实际label, 
            param2: 时间cuo 或者 时间间隔 
            param3: 到某个时间点的回调函数数组 参考{{timePassed=nil(为空默认为总时长),func = function() end},{timePassed=20,func = function() end}}
            param4: 时间步长

    reset: 参数同create

    clean: 停止当前计时

    使用时可以配合utils.autoManageClass 在创建时候加入自动管理
    local tc = utils.attachCDForLabel(...)
    self:autoManageNode(tc)
]]

local cdLabel = class("cdLabel")

function cdLabel.createWithTable(params)
    assert(params.innerText)
    local ret = cdLabel.new()
    ret:initWithParam(params.innerText,params.timeDuration,params.schedule_cb,params.timeStep,params.postfix, params.prefix,params.otherParams, params.timePostfix)
    return ret
end

function cdLabel.create(innerText,timeDuration,schedule_cb,timeStep,postfix,prefix,otherParams, timePostfix)
    assert(innerText)
    local ret = cdLabel.new()
    ret:initWithParam(innerText,timeDuration,schedule_cb,timeStep,postfix,prefix,otherParams, timePostfix)
    return ret
end

function cdLabel:initWithParam(innerText,timeDuration,schedule_cb,timeStep,postfix,prefix,otherParams, timePostfix)
    
    self.m_innerText = innerText
    self.m_otherParams = otherParams
    self.m_noCallWhenDuration0 = otherParams and otherParams.noCallWhenDuration0 or false

    innerText.m_cdIns = self

    local function onNodeEvent(event)
        if event == "cleanup" then
            unregisterScriptObserver(self.m_innerText,"app.enter.foreground")
        end
    end

    innerText:registerScriptHandler(onNodeEvent)

    -- local inner_mt = getmetatable(innerText)

    -- inner_mt.reset = handler(self, self.resetInner)

    timeDuration = timeDuration or 0
    timeStep = timeStep or 1

    self.m_timeDuration = timeDuration
    self.m_timeStep = timeStep
    self.m_schedule_cb = schedule_cb
    self.m_nowCount = 0
    self.m_endTime = nil
    self.m_postfix = postfix
    self.m_timePostfix = timePostfix
    self.m_prefix = prefix
    self.m_entryActTag = 1

    self:_resetDuration()
    self:start()

    registerScriptObserver(self.m_innerText,self.onEnterForeground,"app.enter.foreground")
end

function cdLabel:reset( timeDuration,schedule_cb,timeStep )
    -- cclog("in cdLabel:reset %s",timeDuration)
    self:cleanHadCalled()

    if timeDuration then
        self.m_endTime = nil
        self.m_timeDuration = timeDuration
        self:_resetDuration()
    end

    if schedule_cb then
        self.m_schedule_cb = schedule_cb
    end

    if timeStep then
        self.m_timeStep = timeStep
    end

    self:start()
end

--[[
    内部兼容方法
]]
function cdLabel:resetInner( inner,timeDuration,schedule_cb,timeStep )
    self:reset(timeDuration,schedule_cb,timeStep)
end

function cdLabel:isValidInnerText(  )
    local invalid = not self.m_innerText --or tolua.type(self.m_innerText) ~= "cc.Node"
    return not invalid
end

function cdLabel:tryCleanEntry(  )
    if not self:isValidInnerText() then
        return
    end
    
    if self.m_innerText:getActionByTag(self.m_entryActTag) then
        self.m_innerText:stopActionByTag(self.m_entryActTag)
    end
end

function cdLabel:onCleanup(  )
    self:cleanHadCalled()
    self:onTimeEnd()
    unregisterScriptObserver(self.m_innerText,"app.enter.foreground")
end

function cdLabel:stop(  )
    self:cleanHadCalled()
    self:onTimeEnd()
end

function cdLabel:onTimeEnd(  )
    -- self:cleanHadCalled()

    self:tryCleanEntry()

    self.m_endTime = nil
    self.m_timeDuration = 0
    self.m_nowCount = 0
end

function cdLabel:_resetDuration( )
    local timeNow = utils.timeNow()
    local timeDuration = (self.m_endTime and self.m_endTime - timeNow) or self.m_timeDuration

    if timeDuration > timeNow then
        timeDuration = timeDuration - timeNow
    elseif math.abs(timeDuration - timeNow) < 15 * 86400 then
        timeDuration = 0
    end

    timeDuration = math.max(0,timeDuration)
    self.m_timeDuration = timeDuration
    self.m_endTime = timeNow + timeDuration
end

function cdLabel:start(  )
    if not self:isValidInnerText() then
        return
    end

    if self.m_timeDuration == 0 and self.m_noCallWhenDuration0 then
        return
    end
    
    self:tryCleanEntry()
    self.m_nowCount = 0
    local act = cc.RepeatForever:create(cc.Sequence:create(cc.CallFunc:create(handler(self,self.updateTime)),cc.DelayTime:create(self.m_timeStep)))
    act:setTag(self.m_entryActTag)
    self.m_innerText:runAction(act)
end

function cdLabel:onEnter(  )
    if not self:isValidInnerText() then
        return
    end
    self:_resetDuration()
    self:start()
end

function cdLabel.onEnterForeground( innerText )
    local self = innerText.m_cdIns

    if not self:isValidInnerText() then
        return
    end
    self:_resetDuration()
    self:start()
end

function cdLabel:onExit(  )
    self:tryCleanEntry()
end

function cdLabel:cleanHadCalled( )
    if self.m_schedule_cb then
        for _,v in ipairs(self.m_schedule_cb) do
            v.__hadCalled = nil
        end
    end
end

function cdLabel:updateTime( )
    local timeNow = utils.timeNow(  )

    self.m_lastTimeStamp = self.m_lastTimeStamp or (timeNow - 1)
    local delta = timeNow - self.m_lastTimeStamp
    self.m_lastTimeStamp = timeNow
    self.m_nowCount = self.m_nowCount + delta

    local leftTime = math.max(self.m_timeDuration - self.m_nowCount,0)
    local nowCount = self.m_timeDuration - leftTime
    if self.m_innerText.m_log then
        cclog("updateTime log %s,%s,%s,%s",self.m_nowCount,self.m_timeDuration,nowCount,self.m_endTime)
    end

    if self.m_postfix then
        self.m_innerText:setString(CC_SECTOA(leftTime) .. self.m_postfix)
    elseif self.m_prefix then
        self.m_innerText:setString(getLang(self.m_prefix,CC_SECTOA(leftTime)))
    elseif self.m_timePostfix then
        self.m_innerText:setString(getLang(self.m_timePostfix)..CC_SECTOA(leftTime))
    else
        self.m_innerText:setString(CC_SECTOA(leftTime))
    end

    if leftTime <= 0 then
        self:onTimeEnd()
    end
    
    if self.m_schedule_cb then
        for i,v in ipairs(self.m_schedule_cb) do
            if not v.__hadCalled and v.func and ((v.timePassed or self.m_timeDuration) <= nowCount) then
                v.__hadCalled = true
                if i == #self.m_schedule_cb and self.m_timeDuration <= nowCount then
                    self:cleanHadCalled()
                end
                v.func()
            end
        end
    end

    -- 此处不应该有任何操作m_innnerTxt 代码 因为上面 m_schedule_cb 可能已经销毁界面
end

return cdLabel