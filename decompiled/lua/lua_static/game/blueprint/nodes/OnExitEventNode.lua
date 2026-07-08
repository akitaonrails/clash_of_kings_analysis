
--[[
    UnitTitle=界面关闭触发器
    UnitCategory=COK/Event
    UnitOrder=0
    TypeIcon=IEventUnit
    ControlRoot
]]
local OnExitEventNode = class("OnExitEventNode", Drequire("game.blueprint.system.BaseEventNode"))

function OnExitEventNode:Definition(vsid, eventBus)
    self.vsid = vsid
    self.eventType = "onExit"
    eventBus:add( self.super.eventTrigger , self)
    --PortLabel=触发调用点
    --summary=当 界面关闭 时，将调用此 出口点
    self.outputTrigger = Drequire("game.blueprint.system.ControlOutput"):create("outputTrigger", self)
end

return OnExitEventNode

