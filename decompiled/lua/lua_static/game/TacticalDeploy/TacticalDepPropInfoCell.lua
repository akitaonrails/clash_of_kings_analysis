local TacticalDepPropInfoCell = class("TacticalDepPropInfoCell",function ( )
    return CCTableViewCell:create()
end)

function TacticalDepPropInfoCell:create()
    local cell = TacticalDepPropInfoCell.new()
    Drequire("game.TacticalDeploy.TacticalDepPropInfoCell_ui"):create(cell)
    return cell
end

function TacticalDepPropInfoCell:refreshCell(info, idx)
    if idx%2 == 0 then
        self.ui.m_cellBG:setVisible(true)
        -- self.ui.m_cellBG:setOpacity(126)
    else
        self.ui.m_cellBG:setVisible(false)
        -- self.ui.m_cellBG:setOpacity(204)
    end
    local name = info.name
    local value = info.value
    local next_value = info.nextValue
    local max_value = info.max_value or ""
    local color_index = tonumber(info.color)
    self.ui.m_name:setString(getLang(name))
    self.ui.m_value:setString(value.."%")
    
    if max_value == "" then
        self.ui.m_nextValue:setString(next_value.."%")
    else
        self.ui.m_nextValue:setString(next_value.."% ".."max ("..max_value.."%)")
    end

    local color = getRGBByQuality(color_index)
    self.ui.m_name:setColor(color)
    self.ui.m_value:setColor(color)
    self.ui.m_nextValue:setColor(color)
    
end
return TacticalDepPropInfoCell