
--[[
    UnitTitle=字符串变量
    UnitCategory=COK/CodeBase
    UnitOrder=0
    TypeIcon=string
]]
local StringNode = class("StringNode", Drequire("game.blueprint.system.BaseNode"))


function StringNode:Definition(vsid, evt)
    self.vsid = vsid

    --PortLabel=字符串值
    --ProtValueType=string
    --summary=字符串值
    self.inputStr = Drequire("game.blueprint.system.ValueInput"):create("inputStr", self, "")

    --PortLabel=字符串值
    --ProtValueType=string
    --summary=字符串值
    self.outputStr = Drequire("game.blueprint.system.ValueOutput"):create("outputStr", self, function(flow)
        return flow:getValue( self.inputStr )
    end)
    
end

return StringNode