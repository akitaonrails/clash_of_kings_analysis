




--[[
    UnitTitle=简单获取多语言
    UnitCategory=COK/i18n
    UnitOrder=0
    TypeIcon=string
]]
local SampleGetLangNode = class("SampleGetLangNode", Drequire("game.blueprint.system.BaseNode"))


function SampleGetLangNode:Definition(vsid, evt)
    self.vsid = vsid

    --PortLabel=多语言id
    --ProtValueType=string
    --summary=多语言id
    self.inputStr = Drequire("game.blueprint.system.ValueInput"):create("inputStr", self, "")

    --PortLabel=获取后的多语言值
    --ProtValueType=string
    --summary=获取后的多语言值
    --PortLabelHidden
    self.outputStr = Drequire("game.blueprint.system.ValueOutput"):create("outputStr", self, function(flow)
        local langId = flow:getValue( self.inputStr )
        return getLang(langId)
    end)
    
end

return SampleGetLangNode