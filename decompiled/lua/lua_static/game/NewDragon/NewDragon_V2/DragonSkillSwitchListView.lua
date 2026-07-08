local DragonSkillSwitchListView = class("DragonSkillSwitchListView", PopupBaseView)

function DragonSkillSwitchListView:ctor(title)
    Drequire("game.CommonPopup.CommonEmptyView_ui"):create(self, 1)
    self.title = title
    self:initView()
end

function DragonSkillSwitchListView:initView()
    -- self.ui.m_titleTxt:setString(self.title)

    local layer = Drequire("game.NewDragon.DragonSkillList_New"):create()
    self:addChild(layer)
end

function DragonSkillSwitchListView:onEnter()
    UIComponent:call("showPopupView", 0)
    self:setTitleName(self.title)
end

return DragonSkillSwitchListView