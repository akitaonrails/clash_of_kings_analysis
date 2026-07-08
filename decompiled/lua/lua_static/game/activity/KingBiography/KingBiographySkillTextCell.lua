local KingBiographySkillTextCell =
    class(
    "KingBiographySkillTextCell",
    function()
        return cc.Layer:create()
    end
)

function KingBiographySkillTextCell:create()
    local cell = KingBiographySkillTextCell.new()
    Drequire("game.activity.KingBiography.KingBiographySkillTextCell_ui"):create(cell, 0)
    cell:initView()
    return cell
end

function KingBiographySkillTextCell:initView()

end

function KingBiographySkillTextCell:refreshCell(data, idx)
    self.ui.m_textLabel:setString(data.text)
    self.ui.m_textLabel:setColor(data.color)
end


return KingBiographySkillTextCell
