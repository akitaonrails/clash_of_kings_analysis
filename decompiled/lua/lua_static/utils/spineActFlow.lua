-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-24 16:55:35

--[[
    描述:spine 动作流, 播放完一个自动播放下一个, 可选最后一个是否循环播放
    usage:
        1. create 
            local spineComp = utils.getExtendClass("spineActFlow",true):create(animaObj)
        2. play action flow 使用以下任意一种均可
            a. spineComp:play(your_callback,isLastOneLoop,{"act1","act2", ...})
            b. spineComp:play(your_callback,isLastOneLoop,"act1","act2", ...)
            c. spineComp:play(your_callback,isLastOneLoop,"act1",{act_name="act2"}, ...)
            d. spineComp:play(your_callback,isLastOneLoop,{{act_name="act1"},{act_name="act2"}, ...})

        3. cb 可传入 table: {dt=x,call_back=your_callback} 用于自定义时长x回调
            spineComp:play({dt=5,call_back=your_callback},isLastOneLoop,"act1","act2", ...)

        
]]

local spineActFlow = class("spineActFlow")
utils.spineActFlow = spineActFlow

function spineActFlow:ctor( animaObj )
    assert(animaObj,'invalid animaObj passed in spineActFlow')
    self.m_animaObj = animaObj

    animaObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
end

function spineActFlow:spineEventHandler( event )
    if event ~= nil and event.type == "complete" then
        if self.m_co then
            coroutine.resume(self.m_co)
        end
	end
end

function spineActFlow:play( cb,isLastOneLoop, ... )
    local use_dt_cb = false
    if type(cb) == "table" then
        local cb2 = cb.call_back
        local dt = cb.dt
        if self.m_prevAct then
            self.m_animaObj:stopAction(self.m_prevAct)
            self.m_prevAct = nil
        end
        self.m_prevAct = utils.getDelayAction(dt,cb2)
        self.m_animaObj:runAction(self.m_prevAct)
        use_dt_cb = true
    end

    local anima_arr = type(...) == "table" and ... or {...}
    local anim_cnt = #anima_arr
    local animationObj = self.m_animaObj
    animationObj:setToSetupPose()
    local co = self.m_co
    if not co then
        co = coroutine.create(function (  )
            self.m_anima_cnt = 0
            for i,v in ipairs(anima_arr) do
                local is_last = i == anim_cnt
                local act_name = type(v) == "string" and v or v.act_name
                animationObj:setAnimation(0, act_name, isLastOneLoop and is_last)
                coroutine.yield()

                if is_last then
                    self.m_co = nil

                    if not use_dt_cb and cb then
                        cb()
                    end
                end
            end
        end)
        coroutine.resume(co)
        self.m_co = co
    end
end

return spineActFlow