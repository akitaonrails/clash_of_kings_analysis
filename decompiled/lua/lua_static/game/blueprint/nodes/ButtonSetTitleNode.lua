--[[
    UnitTitle=设置按钮文本
    UnitCategory=COK/UI_button
    UnitOrder=0
    TypeIcon=Button
]]
local ButtonSetTitleNode = class("ButtonSetTitleNode", Drequire("game.blueprint.system.BaseNode"))

function ButtonSetTitleNode:Definition(vsid, evt)
    self.vsid = vsid

    --PortLabelHidden
    --matchOutput=outputTrigger
    self.inputTrigger = Drequire("game.blueprint.system.ControlInput"):create("inputTrigger", self, self.inputTrigger )
    
    --PortLabelHidden
    self.outputTrigger = Drequire("game.blueprint.system.ControlOutput"):create("outputTrigger", self)

    --PortLabel=按钮的 Assignment Var 值
    --ProtValueType=string
    --summary=该值用于指向界面中的 按钮 组件
    self.assignmentVar = Drequire("game.blueprint.system.ValueInput"):create("assignmentVar", self, "")

    --PortLabel=按钮文本
    --ProtValueType=string
    --summary=按钮上的文本
    self.btnLabel = Drequire("game.blueprint.system.ValueInput"):create("btnLabel", self, "Test")
    
end

function ButtonSetTitleNode:inputTrigger(flow)
    -- dump(flow)
    local btn = flow.refPanel.ui[ flow:getValue(self.assignmentVar) ]
    if btn == nil then 
        --按钮组件不存在，此处应该连接到 调试器
        return
    end

    -- dump(flow:getValueWithKey("btnLabel") )
    CCCommonUtilsForLua:setButtonTitle(btn, flow:getValueWithKey("btnLabel")) --flow:getValue(self.btnLabel))
    return self.outputTrigger
end

return ButtonSetTitleNode