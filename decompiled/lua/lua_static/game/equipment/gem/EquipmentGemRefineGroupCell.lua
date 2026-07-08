--[[ 
    装备宝石：选取精炼组单元格
    @author: Awen
    @date: 2021-03-24
 ]]
local EquipmentGemRefineGroupCell = class("EquipmentGemRefineGroupCell", function() return cc.Layer:create() end)

function EquipmentGemRefineGroupCell:create()
    local view = EquipmentGemRefineGroupCell.new()
    Drequire("game.equipment.gem.EquipmentGemRefineGroupCell_ui"):create(view)
    return view
end

function EquipmentGemRefineGroupCell:refreshCell(info, idx)
    self.ui.m_labelTitle:setString(getLang(info.description))

    -- 宝石
    self.ui:setTableViewDataSource("m_tableView", info.gems)
end

return EquipmentGemRefineGroupCell