--[[ 
    首充礼包奖励单元格
    2019.7.19   Awen
 ]]
local integrateFirstChargeCell = class("integrateFirstChargeCell", function()
    return cc.Layer:create()
end)

function integrateFirstChargeCell:create()
    local view = integrateFirstChargeCell.new()
    Drequire("game.WelfareIntegrate.firstCharge.integrateFirstChargeCell_ui"):create(view, 0)
    return view
end

function integrateFirstChargeCell:refreshCell(info, idx)
    self.ui.m_nodeIcon:removeAllChildren()
    self.ui.m_labelCount:setString("")
    LibaoCommonFunc.createItemInfoShow(info, self.ui.m_nodeIcon, 80, nil, self.ui.m_labelCount, nil, true)
end

return integrateFirstChargeCell