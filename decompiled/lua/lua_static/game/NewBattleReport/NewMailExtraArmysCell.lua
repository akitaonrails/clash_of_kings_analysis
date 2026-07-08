local MailExtraArmysCell = Drequire("game.Mail.extra.MailExtraArmysCell")
local NewMailExtraArmysCell = class('NewMailExtraArmysCell', MailExtraArmysCell)

function NewMailExtraArmysCell:create(mailInfo)
    local cell = NewMailExtraArmysCell.new()
    CCBLoadFile('NewMailExtraArmysCell', cell)
    cell:initView(mailInfo)
    return cell
end

function NewMailExtraArmysCell:updateItems()
    -- 刷新item
    if not self.m_item then 
        local NewMailExtraArmysItem = Drequire('game.NewBattleReport.NewMailExtraArmysItem')
        self.m_item = NewMailExtraArmysItem:create(self.m_mailInfo)
        self.m_nodeItems:addChild(self.m_item)
    end
    self.m_item:refreshItem(self.m_info, self.m_idx, self.m_info.enemyId) 
end

return NewMailExtraArmysCell