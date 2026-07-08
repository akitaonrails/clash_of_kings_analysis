--[[ 
    装备宝石：宝石图鉴组宝石单元格
    @author: Awen
    @date: 2020-08-18
 ]]
local EquipmentGemBuffGroupGemCell = class("EquipmentGemBuffGroupGemCell", function() return cc.Layer:create() end)

function EquipmentGemBuffGroupGemCell:create()
    local view = EquipmentGemBuffGroupGemCell.new()
    Drequire("game.equipment.gem.EquipmentGemBuffGroupGemCell_ui"):create(view)
    return view
end

function EquipmentGemBuffGroupGemCell:refreshCell(info, idx)
    local color = CCCommonUtilsForLua:call("getPropByIdGroup", "gem", info.id, "color")

    local itemData = {
        type = RewardTypeConfig.R_EQUIPMENT_GEM,
        value = {id = info.id}
    }
    LibaoCommonFunc.createRewardItemInfo(itemData, self.ui.m_nodeIcon, 80, nil, nil, nil, true)
    local count = self.ui.m_nodeIcon:getChildrenCount()
    for index = 1, count do
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_nodeIcon:getChildByIndex(index - 1), not info.active)
    end
end

return EquipmentGemBuffGroupGemCell