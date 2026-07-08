local GodGiftHelpRuleCell = class("GodGiftHelpRuleCell", cc.Layer)

function GodGiftHelpRuleCell:create(idx)
    local cell = GodGiftHelpRuleCell.new()
    Drequire("game.CommonPopup.RankActComponent.RankActInfoCell_ui"):create(cell, 0)
    return cell
end

function GodGiftHelpRuleCell:refreshCell(info, idx)    
    if idx % 2 == 1 then
        self.ui.m_bg:setVisible(false)
    else
        self.ui.m_bg:setVisible(true)
    end
    self.ui.m_titleNode:removeAllChildren() 
    self.ui.m_btnNode:setVisible(false)
    self.ui.m_labelName:setString(getLang(info.dialog, info.num))

    local scoreStr = "+" .. CC_CMDITOA(atoi(info.value))
    self.ui.m_labelScore:setString(scoreStr)
end

return GodGiftHelpRuleCell
