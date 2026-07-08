local AncestralMonsterCell = class("AncestralMonsterCell", cc.TableViewCell)

function AncestralMonsterCell:create()
    local cell = AncestralMonsterCell.new()
    Drequire("game.Battlefield.AncestralMonsterCell_ui"):create(cell, 0)
    return cell
end

function AncestralMonsterCell:refreshCell(info, idx)
    local path = info.icon .. ".png"
    local icon = CCLoadSprite:call("createSprite", path)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon)

    CCCommonUtilsForLua:setSpriteMaxSize(icon, 38, true)

    self.ui.m_descLabel:setString(getLang(info.desc))
end

return AncestralMonsterCell