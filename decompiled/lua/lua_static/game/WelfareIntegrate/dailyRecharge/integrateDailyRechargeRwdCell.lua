local integrateDailyRechargeRwdCell = class("integrateDailyRechargeRwdCell", function()
    return cc.Layer:create()
end)

function integrateDailyRechargeRwdCell:create()
    local view = integrateDailyRechargeRwdCell.new()
    Drequire("game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeRwdCell_ui"):create(view, 0)
    return view
end

function integrateDailyRechargeRwdCell:refreshCell(info, idx)
    self.ui.m_iconSpNode:removeAllChildren()
    self.ui.m_iconNumLabel:setString("")
    -- createItemInfoShow(itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode, touchIcon)
    LibaoCommonFunc.createItemInfoShow(info, self.ui.m_iconSpNode, 76, nil, self.ui.m_iconNumLabel, nil, true)
end

return integrateDailyRechargeRwdCell