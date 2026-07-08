local SignNameView = class("SignNameView", Drequire("game.Spy.PlayerSearchView"))

function SignNameView:initText()
    self.ui.m_nameLabel:setString(getLang("45000879"))
    self.ui.m_msgLabel:setString(getLang("45000881"))
    self.m_editBox:setPlaceHolder(getLang("45000887"))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("confirm"))
end

function SignNameView:beChecking(tname)
    self.ui.m_msgLabel:setString(getLang("4100006"))
    self.m_editBox:setPlaceHolder(tname)
    self.m_editBox:setEnabled(false)
    self.ui.m_okBtn:setEnabled(false)
end

function SignNameView:requestData(nickName)    
    local function confirm()
        require("game.worldCraft.match.MatchController").getInstance():signName(nickName)
    end
    YesNoDialog:show(getLang("45000880"), confirm)
end

function SignNameView:getDataBack(param)
	local data = dictToLuaTable(param)
    if data.infoDic and data.infoDic.tname then
        self:beChecking(data.infoDic.tname)
    end
end

function SignNameView:onEnter()
    registerScriptObserver(self, self.getDataBack, "msg.craft.signName")
end

function SignNameView:onExit()
    unregisterScriptObserver(self, "msg.craft.signName")
end

return SignNameView