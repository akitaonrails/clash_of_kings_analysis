local EquipmentGemDecomposingViewCell = class("EquipmentGemDecomposingViewCell",
    function()
        return cc.Layer:create()
    end
)
EquipmentGemDecomposingViewCell.__index = EquipmentGemDecomposingViewCell

function EquipmentGemDecomposingViewCell:create()
    local ret = EquipmentGemDecomposingViewCell.new()
    Drequire("game.equipment.gem.EquipmentGemDecomposingViewCell_ui"):create(ret)
    return ret
end

function EquipmentGemDecomposingViewCell:refreshCell(info, idx)
	LibaoCommonFunc.createItemInfoShow({type=0, itemId=info.id, num=info.num}, self.ui.m_nodeItem, 80, nil, self.ui.m_iconNumLabel, nil, true)
end

return EquipmentGemDecomposingViewCell