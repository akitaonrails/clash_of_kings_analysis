local AncestralBuffCell = class("AncestralBuffCell", cc.Layer)

function AncestralBuffCell:ctor(info)
    Drequire("game.Battlefield.AncestralBuffCell_ui"):create(self, 0)
    
    self.info = info
    self:refreshCell()
end

function AncestralBuffCell:refreshCell()
    local icon = CCLoadSprite:call("createSprite", self.info.icon .. ".png")
    self.ui.m_iconNode:addChild(icon)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 32, true)

    self.ui.m_nameLabel:setString(getLang(self.info.name))
    self.ui.m_descLabel:setString(getLang(self.info.dialog, self.info.para))
end

return AncestralBuffCell