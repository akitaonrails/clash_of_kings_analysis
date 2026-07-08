local PasswordView = class("PasswordView", Drequire("game.Spy.PlayerSearchView"))

function PasswordView:initText()
    self.ui.m_nameLabel:setString(getLang("52034532"))
    self.ui.m_msgLabel:setString(getLang("52034533"))
    self.m_editBox:setPlaceHolder(getLang("52034534"))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("confirm"))
end

function PasswordView:requestData(password)
    require("game.worldCraft.room.RoomController").getInstance():reqRoomEnter(self.m_item, password)
    PopupViewController:call("removePopupView", self)
end

return PasswordView