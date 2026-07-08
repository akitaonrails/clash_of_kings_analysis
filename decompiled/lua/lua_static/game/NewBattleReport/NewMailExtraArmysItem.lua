local MailExtraArmysItem = Drequire("game.Mail.extra.MailExtraArmysItem")
local NewMailExtraArmysItem = class('NewMailExtraArmysItem', MailExtraArmysItem)

function NewMailExtraArmysItem:create(mailInfo)
    local item = NewMailExtraArmysItem.new()
    CCBLoadFile('NewMailExtraArmysItem', item)
    item:initView(mailInfo)
    return item
end

return NewMailExtraArmysItem