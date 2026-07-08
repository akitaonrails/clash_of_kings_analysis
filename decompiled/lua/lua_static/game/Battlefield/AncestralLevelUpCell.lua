local AncestralLevelUpCell = class("AncestralLevelUpCell", cc.TableViewCell)

function AncestralLevelUpCell:create()
    local cell = AncestralLevelUpCell.new()
    Drequire("game.Battlefield.AncestralLevelUpCell_ui"):create(cell, 0)
    return cell
end

function AncestralLevelUpCell:refreshCell(info, idx)
    local path = info.icon .. ".png"
    local icon = CCLoadSprite:call("createSprite", path)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon)

    CCCommonUtilsForLua:setSpriteMaxSize(icon, 58, true)

    self.ui.m_nameLabel:setString(getLang(info.name))

    self.ui.m_numLabel:setString(info.num)
end

return AncestralLevelUpCell