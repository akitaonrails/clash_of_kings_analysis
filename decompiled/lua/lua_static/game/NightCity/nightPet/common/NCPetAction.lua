-- @Author: yanwei
-- @Date: 2021-10-09 15:50:25
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-10-09 15:50:25
-- 动作相关
local NCPetAction = class("NCPetAction")

function NCPetAction:create(target)
    local action = NCPetAction.new()
    action:initAction(target)
    return action
end

function NCPetAction:initAction(target)
    self.m_target = target
    self.m_duration = 0
    self.m_current = 0
    self.m_callfunc = nil
    self.m_endfunc = nil
    
    local function onPetNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == 'cleanup' then
            self:onCleanup()
        end
    end
    target:registerScriptHandler(onPetNodeEvent)
end

function NCPetAction:startProgressAction(duration, to, width, endFunc)
    -- 进度
    self:unschedule()
    self.m_current = 0
    self.m_duration = duration
    local clip = tolua.cast(self.m_target, "ClippingRectangleNode")
    if not clip then
        return
    end
    local rect = clip:getClippingRegion()
    clip:setClippingRegion(rect)
    local startWidth = rect.width
    local endWidth = width*to
    self.m_callfunc = function ()
        local percent = math.min(self.m_current/self.m_duration, 1)
        local nowWidth = startWidth+(endWidth-startWidth)*percent
        rect.width = nowWidth
        clip:setClippingRegion(rect)
    end

    self.m_endfunc = endFunc

    self:schedule()
end

function NCPetAction:stopAction()
    self:unschedule()
end

function NCPetAction:schedule()
    self:unschedule()
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc( function (dt)
        -- body
        self:update(dt)
    end , 0, false)
end

function NCPetAction:unschedule()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function NCPetAction:update(dt)
    if self.m_callfunc then
        self.m_callfunc()
        if self.m_current>=self.m_duration then
            if self.m_endfunc then
                self.m_endfunc()
            end
            self:unschedule()
        end
    end
    self.m_current = self.m_current+dt
end

function NCPetAction:onEnter()
    -- body
end

function NCPetAction:onExit()
    -- body
end

function NCPetAction:onCleanup()
    -- body
    self:unschedule()
end

return NCPetAction