
--[[
    这是一个标准的 事件类型节点，在编写新的事件触发节点时，应该参考此 节点 实现
    UnitTitle=界面初始化触发
    UnitCategory=COK/Event
    UnitOrder=0
    TypeIcon=IEventUnit
    ControlRoot
]]
local OnInitEventNode = class("OnInitEventNode", Drequire("game.blueprint.system.BaseEventNode"))

--[[
    Definition 函数是每个Node必须要实现的方法
    在事件类型的节点实现中，必须包含一下内容，同时，只有 self.eventType 的值可以修改，其他变量需要完全复制
]]
function OnInitEventNode:Definition(vsid, eventBus)
    self.vsid = vsid
    self.eventType = "onInit"
    eventBus:add( self.super.eventTrigger , self)
    --PortLabel=触发调用点
    --summary=当 初始化 时，将调用此 出口点 (注意：此时界面还没有打开)
    self.outputTrigger = Drequire("game.blueprint.system.ControlOutput"):create("outputTrigger", self)
end

return OnInitEventNode