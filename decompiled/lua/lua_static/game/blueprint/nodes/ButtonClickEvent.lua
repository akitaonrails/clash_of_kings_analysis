




--[[
    UnitTitle=按钮点击触发
    UnitCategory=COK/Event
    UnitOrder=0
    TypeIcon=IEventUnit
    ControlRoot
]]
local ButtonClickEvent = class("ButtonClickEvent", Drequire("game.blueprint.system.BaseNode"))

function ButtonClickEvent:eventTrigger(data)
    local tag = self.eventTag:getValue()
    dump(tag)
    if data.eventType == self.eventType and data.eventTag == tag then 
        local key = self.outputTrigger.key
        local flow = Drequire("game.blueprint.system.Flow").new(self)
        -- flow.aabb = "ppp"
        -- flow.panel = nil
        data.callback(data.target, self.vsid, key, flow)
    end
end


--[[
    Definition 函数是每个Node必须要实现的方法
    在事件类型的节点实现中，必须包含一下内容，同时，只有 self.eventType 的值可以修改，其他变量需要完全复制
]]
function ButtonClickEvent:Definition(vsid, eventBus)
    self.vsid = vsid
    self.eventType = "onButtonClick"
    eventBus:add( self.eventTrigger , self)
    --PortLabel=触发调用点
    --summary=当 初始化 时，将调用此 出口点 (注意：此时界面还没有打开)
    self.outputTrigger = Drequire("game.blueprint.system.ControlOutput"):create("outputTrigger", self)

    --PortLabel=事件名
    --ProtValueType=string
    --summary=按钮触发的事件名
    self.eventTag = Drequire("game.blueprint.system.ValueInput"):create("eventTag", self, "")
end

return ButtonClickEvent