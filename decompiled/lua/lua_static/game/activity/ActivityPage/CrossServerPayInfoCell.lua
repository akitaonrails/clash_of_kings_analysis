-------------------------------------------- CrossServerPayInfoCell Start --------------------------------------------
local CrossServerPayInfoCell = class("CrossServerPayInfoCell", function()
    return cc.Layer:create()
end)

function CrossServerPayInfoCell:create()
    local ret = CrossServerPayInfoCell.new()
    Drequire("game.activity.ActivityPage.CrossServerPayInfoCell_ui"):create(ret)
    return ret
end

function CrossServerPayInfoCell:refreshCell(info , idx)
    self.m_info = info
    self.ui.m_nodeThreeRows:setVisible(true)
    self.ui.m_row1Label:setString(tostring(info.content[1]))
    local dollarStr = LuaController:call("getDollarString", "", info.content[2])
    self.ui.m_row2Label:setString(dollarStr)
    self.ui.m_row3Label:setString(tostring(info.content[3]))
    -- self.ui.m_row1Label:setColor(info.color)
    -- self.ui.m_row2Label:setColor(info.color)
    -- self.ui.m_row3Label:setColor(info.color)
end

-------------------------------------------- CrossServerPayInfoCell End --------------------------------------------

return CrossServerPayInfoCell