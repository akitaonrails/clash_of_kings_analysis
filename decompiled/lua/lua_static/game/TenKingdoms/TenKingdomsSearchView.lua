---十大王国 搜索王国界面

local TenKingdomsSearchView = class("TenKingdomsSearchView", Drequire("game.Spy.PlayerSearchView"))

function TenKingdomsSearchView:initText()
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC) 
	self.ui.m_msgLabel:setString(getLang("52095516"))
	self.m_editBox:setPlaceHolder(getLang("52095517"))

	
	self.ui.m_nameLabel:setString(getLang("52095516"))

	self.ui.m_msgLabel:setString(getLang("52095518"))
end


function TenKingdomsSearchView:onOkBtnClick()
	local text = self.m_editBox:getText()
	if text == "" then
		return
	end
	local id = tonumber(text)
	if not id then
		LuaController:flyHint("","",getLang("176259")) 
		return
	end
	self.ui.m_okBtn:setEnabled(false)
    require("game.TenKingdoms.TenKingdomsController").getInstance():openSendView(text)
    PopupViewController:call("removePopupView", self)
end

return TenKingdomsSearchView