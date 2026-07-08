local ChangeServer2025CostDetailCell = class("ChangeServer2025CostDetailCell", cc.Layer)

function ChangeServer2025CostDetailCell:create(idx)
    local cell = ChangeServer2025CostDetailCell.new()
    Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025CostDetailCell_ui"):create(cell, 0)
    return cell
end

function ChangeServer2025CostDetailCell:refreshCell(info, idx)
    self.ui.m_labelName:setString(info.show)
    self.ui.m_labelScore:setString(info.cost)
    if idx == atoi(info.myRankPos) then
        self.ui.m_bg:setVisible(true)
        self.ui.m_labelName:setColor(cc.c3b(255, 35, 35))
        self.ui.m_labelScore:setColor(cc.c3b(255, 35, 35))
    else
        self.ui.m_bg:setVisible(false)
        self.ui.m_labelName:setColor(cc.c3b(236, 220, 170))
        self.ui.m_labelScore:setColor(cc.c3b(236, 220, 170))
    end
    -- if idx % 2 == 1 then
    --     self.ui.m_bg:setVisible(false)
    -- else
    --     self.ui.m_bg:setVisible(true)
    -- end
end

return ChangeServer2025CostDetailCell
