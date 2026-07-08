local ExtraQueueChargeCell = class("ExtraQueueChargeCell", function()
    return cc.Layer:create()
end)

function ExtraQueueChargeCell:create()
    local view = ExtraQueueChargeCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"ExtraQueueChargeCell.ccbi",0,nil,true)
    return view
end

function ExtraQueueChargeCell:refreshCell(info, idx)
    self.ui.m_nodeIcon:removeAllChildren()
    self.ui.m_labelCount:setString("")
    LibaoCommonFunc.createItemInfoShow(info, self.ui.m_nodeIcon, 80, nil, self.ui.m_labelCount, nil, true)
end

return ExtraQueueChargeCell