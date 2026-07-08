--[[ 
    装备宝石：单元格
    2021.1.18   Awen
 ]]

local EquipmentGemChangeCell = class("EquipmentGemChangeCell", function() return cc.Layer:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemChangeCell:create()
    local view = EquipmentGemChangeCell.new()
    Drequire("game.equipment.gem.EquipmentGemChangeCell_ui"):create(view)
    return view
end

function EquipmentGemChangeCell:refreshCell(info, idx)
    self.v_data = info
    if table.isNilOrEmpty(self.v_data) then
        self.ui.m_nodeGemInfo:setVisible(false)
        self.ui.m_nodeGo:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("119069"))  --119069=前往
    else
        self.ui.m_nodeGemInfo:setVisible(true)
        self.ui.m_nodeGo:setVisible(false)
        EquipmentGemController:addGemIcon(self.v_data, self.ui.m_nodeGem, self.ui.m_labelName, self.ui.m_labelLevel, true)
        self.ui.m_nodeRecommend:setVisible(self.v_data.extra.recommend)
        self.ui.m_labelEffect:setString(string.format("%s%s(max:%s)", getLang(self.v_data.effect_dialog),EquipmentGemController:getGemEffectValue(self.v_data, true)))
        if self.v_data.extra and self.v_data.extra.isInlay then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("221267"))  --221267=更换
        else
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("221265"))  --221265=镶嵌
        end
    end
end

function EquipmentGemChangeCell:onClickBtn()
    if table.isNilOrEmpty(self.v_data) then
        CCCommonUtilsForLua.jumpToTarget(7, "65")
    elseif self.v_data.extra then
        require("game.equipment.gem.EquipmentGemCommand").reqInlay(self.v_data.extra.equipUuid, self.v_data.extra.pos, self.v_data.uuid)
    end
end

return EquipmentGemChangeCell