--新服金币礼包 fhb 20190926

local integrateGoldGiftCell = class("integrateGoldGiftCell", function()
    return cc.Layer:create()
end)

function integrateGoldGiftCell:create()
    local view = integrateGoldGiftCell.new()
    Drequire("game.WelfareIntegrate.newServerGoldGift.integrateGoldGiftCell_ui"):create(view, 0)
    return view
end

function integrateGoldGiftCell:refreshCell(info, idx)
    self.ui.m_nodeIcon:removeAllChildren()
    self.ui.m_labelCount:setString("")
    LibaoCommonFunc.createItemInfoShow(info, self.ui.m_nodeIcon, 80, nil, self.ui.m_labelCount, nil, true)
end

return integrateGoldGiftCell