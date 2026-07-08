local EquipmentStrength2026CostCell = class("EquipmentStrength2026CostCell", function()
    return cc.Layer:create()
end)

function EquipmentStrength2026CostCell:create(index, info)
	local view = EquipmentStrength2026CostCell.new()
    Drequire("game.equipment.EquipmentUpgrade.EquipmentStrength2026CostCell_ui"):create(view)
    view:initView(info, index)
	return view
end

function EquipmentStrength2026CostCell:ctor(info)
    
end

function EquipmentStrength2026CostCell:initView(info, index)
    self:refreshCell(info, index)
end

function EquipmentStrength2026CostCell:refreshCell(info, idx, tab)
    self.m_info = info
    self.ui.m_nodeIcon:removeAllChildren()
    local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", tonumber(info.id))
    if toolInfo then
        local itemData = {
            type = 0,
            itemId = tostring(info.id),
        }
        LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_nodeIcon, 70, nil, nil, nil, true)
        local ownNum = toolInfo:call("getCNT")
        local numStr = ownNum..'/'..tostring(info.num)
        self.ui.m_costLabel:setString(numStr)
        if ownNum < tonumber(info.num) then
            self.ui.m_costLabel:setColor(cc.c3b(245,20,20))
        else
            self.ui.m_costLabel:setColor(cc.c3b(182,158,119))
        end
    end
end

function EquipmentStrength2026CostCell:onClickAdd()
    if not self.m_info then
        return
    end
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_info.id)
    PopupViewController:call("addPopupView", view)
end

return EquipmentStrength2026CostCell