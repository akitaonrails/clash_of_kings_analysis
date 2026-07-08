--[[ 
    装备宝石：挖掘概率单元格
    2021.3.12   Awen
 ]]
local EquipmentGemRateNewCell = class("EquipmentGemRateNewCell", function() return cc.Layer:create() end)

function EquipmentGemRateNewCell:create(data, idx)
    local ret = EquipmentGemRateNewCell.new()
    Drequire("game.equipment.gem.EquipmentGemRateNewCell_ui"):create(ret)
    ret:initView(data, idx)
    return ret
end

function EquipmentGemRateNewCell:initView(data, idx)
end

function EquipmentGemRateNewCell:refreshCell(data, idx)
    self.ui.m_labelName:setString(data.name)
    self.ui.m_labelRate:setString(data.rate)
    self.ui.cellFrameBg:setVisible(idx % 2 == 0)
end

return EquipmentGemRateNewCell