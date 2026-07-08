
 local FactionDetailCellEffectViewCell = class("FactionDetailCellEffectViewCell",
 function()
     return cc.Layer:create()
 end
 )
 
 function FactionDetailCellEffectViewCell:create()
     local cell = FactionDetailCellEffectViewCell.new()
     Drequire("game.NewWorld.FactionDetailCellEffectViewCell_ui"):create(cell, 0)
     return cell
 end
 
 function FactionDetailCellEffectViewCell:refreshCell(data, idx) 
    self.ui.m_node2:setVisible(data.type == 2)
    self.ui.m_node1:setVisible(data.type == 1)
    if data.type == 1 then
        self.ui.m_des1:setString(data.str)
        self.ui.m_node1:setPositionY(40)
    elseif data.type == 2 then
        self.ui.m_node2:setPositionY(15)
        local desc = getLang(DataController.LuaEffectController:getEffectDescStr(data.buff))
        local value = DataController.LuaEffectController:getEffectFormatStr(data.buff, data.value)
        self.ui.m_des:setString(desc)
        self.ui.m_value:setString(value)
    end
 end
 
 
 return FactionDetailCellEffectViewCell