local DragonSkillChangeName = class("DragonSkillChangeName", Drequire("game.Spy.PlayerSearchView"))

function DragonSkillChangeName:initText()
    self.ui.m_nameLabel:setString(getLang("52034831"))
    self.ui.m_msgLabel:setString(getLang("52034832"))
    self.m_editBox:setPlaceHolder(getLang("105205"))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("confirm"))
end

function DragonSkillChangeName:requestData(nickName)    
    -- local function confirm()
    require("game.NewDragon.NewDragon_V2.SkillSwitchManager"):changeName(self.m_heroid, self.m_item, nickName)
    self:call("closeSelf")
    -- end
    -- YesNoDialog:show(getLang("45000880"), confirm)
end

return DragonSkillChangeName