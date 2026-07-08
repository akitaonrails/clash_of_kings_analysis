local TacticalDepTotalPreCell = class("TacticalDepTotalPreCell",function ( )
    return CCTableViewCell:new()
end)

function TacticalDepTotalPreCell:create()
    local cell = TacticalDepTotalPreCell.new()
    Drequire("game.TacticalDeploy.TacticalDepTotalPreCell_ui"):create(cell)
    return cell    
end

function TacticalDepTotalPreCell:refreshCell(info, idx)
    ------------------init------------------
    self.ui.m_name:setString("")
    self.ui.m_value:setString("")
    self.ui.m_cellBG1:setVisible(false)
    self.ui.m_cellBG2:setVisible(false)    
    self.ui.m_cellBG3:setVisible(false)    
    self.ui.m_labelNode:setPositionY(15)
    self.ui.m_name:setSystemFontSize(16)
    self.ui.m_title:setString("")
    ------------------init------------------

    
    local name = info.Dialog_name or ""
    local dialog_color = tonumber(info.dialog_color) or 1
    local type = tonumber(info.dialog_type) or 4
    local value = info.dialog_value or ""
    local nameTxt = getLang(name)
    if type == 1 then
        self.ui.m_cellBG1:setVisible(true)
        self.ui.m_labelNode:setPositionY(22.0)
        self.ui.m_name:setSystemFontSize(18)
        self.ui.m_title:setString(nameTxt)
        nameTxt = ""
    elseif type == 2 then
        self.ui.m_cellBG2:setVisible(true)
        self.ui.m_labelNode:setPositionY(20.0)
        self.ui.m_name:setSystemFontSize(18)
        nameTxt = "  "..nameTxt
    elseif type == 3 then
        self.ui.m_cellBG3:setVisible(true)
        self.ui.m_labelNode:setPositionY(20.0)
        self.ui.m_name:setSystemFontSize(18)
        nameTxt = "   "..nameTxt
    elseif type == 4 then    
        nameTxt = "  "..nameTxt
    elseif type == 5 then
        nameTxt = "   "..nameTxt
        self.ui.m_labelNode:setPositionY(25.0)
    end
    
    self.ui.m_name:setString(nameTxt)
    if value ~= "" then
        self.ui.m_value:setString(value.."%")
    end
    local color = getRGBByQuality(dialog_color)
    self.ui.m_name:setColor(color)
    self.ui.m_value:setColor(color)
end

return TacticalDepTotalPreCell