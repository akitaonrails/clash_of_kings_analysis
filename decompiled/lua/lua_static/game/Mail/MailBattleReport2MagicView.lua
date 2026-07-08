--[[ 
	新战报-魔法界面
	2019.10.29	Awen
 ]]
local MailBattleReport2MagicView = class("MailBattleReport2MagicView", function() return PopupBaseView:create() end)
local MailManager = require("game.Mail.MailManager").getInstance()

function MailBattleReport2MagicView.create(data)
    local view = MailBattleReport2MagicView.new()
    Drequire("game.Mail.MailBattleReport2MagicView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    if view:initView(data) then
        return view
    end
end
 
function MailBattleReport2MagicView:initView(data)
    if data and data.magicInfoDetail then
        local _size = #data.magicInfoDetail
        if _size < 4 then
            for i = _size + 1, 4 do
                table.insert(data.magicInfoDetail, {})
            end
        end
        self.ui:setTableViewDataSource("m_tableView", data.magicInfoDetail)
        return true
    end
end

-- 点击关闭
function MailBattleReport2MagicView:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function MailBattleReport2MagicView:onTouchBegan(x, y)
    if touchInside(self.ui.m_bg, x, y) then
        return false
    end
    return true
end

function MailBattleReport2MagicView:onTouchMoved(x, y)
end

function MailBattleReport2MagicView:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return MailBattleReport2MagicView