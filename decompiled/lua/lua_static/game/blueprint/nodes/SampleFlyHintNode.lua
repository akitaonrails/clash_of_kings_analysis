



--[[
    UnitTitle=单文本tips
    UnitCategory=COK/UI_tips
    UnitOrder=0
    TypeIcon=Button
]]
local SampleFlyHintNode = class("SampleFlyHintNode", Drequire("game.blueprint.system.BaseNode"))

function SampleFlyHintNode:Definition(vsid, evt)
    self.vsid = vsid

    --PortLabelHidden
    --matchOutput=outputTrigger
    self.inputTrigger = Drequire("game.blueprint.system.ControlInput"):create("inputTrigger", self, self.inputTrigger )
    
    --PortLabelHidden
    self.outputTrigger = Drequire("game.blueprint.system.ControlOutput"):create("outputTrigger", self)

    --PortLabel=文本
    --ProtValueType=string
    --summary=显示的文本
    self.tipsLabel = Drequire("game.blueprint.system.ValueInput"):create("tipsLabel", self, "Test")
    
end

function SampleFlyHintNode:inputTrigger(flow)
    local str = flow:getValue(self.tipsLabel)
    CCCommonUtilsForLua:call("flyHint", "", str)
    return self.outputTrigger
end

return SampleFlyHintNode