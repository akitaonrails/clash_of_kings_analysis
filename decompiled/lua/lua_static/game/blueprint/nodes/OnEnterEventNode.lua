
--[[
    UnitTitle=界面打开触发器
    UnitCategory=COK/Event
    UnitOrder=0
    TypeIcon=IEventUnit
    ControlRoot
]]
local OnEnterEventNode = class("OnEnterEventNode", Drequire("game.blueprint.system.BaseEventNode"))

function OnEnterEventNode:Definition(vsid, eventBus)
    self.vsid = vsid
    self.eventType = "onEnter"
    eventBus:add( self.super.eventTrigger , self)
    --PortLabel=触发调用点
    --summary=当 界面打开 时，将调用此 出口点
    self.outputTrigger = Drequire("game.blueprint.system.ControlOutput"):create("outputTrigger", self)
end

return OnEnterEventNode

