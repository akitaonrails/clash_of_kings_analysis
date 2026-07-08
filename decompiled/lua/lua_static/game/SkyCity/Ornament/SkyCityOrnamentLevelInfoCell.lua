

local SkyCityOrnamentLevelInfoCell = class("SkyCityOrnamentLevelInfoCell", cc.Layer)

function SkyCityOrnamentLevelInfoCell:create()
    local cell = SkyCityOrnamentLevelInfoCell.new()
    Drequire("game.SkyCity.Ornament.SkyCityOrnamentLevelInfoCell_ui"):create(cell, 0)
    return cell
end

function SkyCityOrnamentLevelInfoCell:refreshCell(data, idx)
    if idx%2 ~= 0 then 
        self.ui.m_bg:setVisible(false)
    else
        self.ui.m_bg:setVisible(true)
    end

    -- dump(data)
    self.ui.m_curLevelBg:setVisible(false)
    if tostring(data.curLevel) == tostring(data.level) then 
        self.ui.m_curLevelBg:setVisible(true)
    end

    -- dump(data)
    self.ui.m_name:setString(data.level)
    self.ui.m_value:setString(data.honor)
end

return SkyCityOrnamentLevelInfoCell