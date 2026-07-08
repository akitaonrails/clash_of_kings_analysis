--[[
    QuickEquipmentDetailCrownPropCell_v2020
    一键换装 - 神器属性 Cell
]]

local QuickEquipmentDetailCrownPropCell_v2020 = class("QuickEquipmentDetailCrownPropCell_v2020", function()
    return cc.Layer:create()
end)


function QuickEquipmentDetailCrownPropCell_v2020:create(idx)
    local view = QuickEquipmentDetailCrownPropCell_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailCrownPropCell_v2020_ui"):create(view, 0)
    if view ~= nil and view:initView() then
        return view
    end
end

function QuickEquipmentDetailCrownPropCell_v2020:initView()

    return true
end

function QuickEquipmentDetailCrownPropCell_v2020:onEnter()
end

function QuickEquipmentDetailCrownPropCell_v2020:onExit()
end

function QuickEquipmentDetailCrownPropCell_v2020:refreshCell(info, idx)
    -- self.m_data = info
    self.ui.m_propLabelL:setString(info.des)
    self.ui.m_propLabelR:setString(info.value)
end

return QuickEquipmentDetailCrownPropCell_v2020