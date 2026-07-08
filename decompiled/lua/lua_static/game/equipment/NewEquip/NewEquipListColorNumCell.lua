-------------------------------------------- NewEquipListColorNumCell Start --------------------------------------------
local NewEquipListColorNumCell = class("NewEquipListColorNumCell", function()
    return cc.Layer:create()
end)

function NewEquipListColorNumCell:create(idx)
    local ret = NewEquipListColorNumCell.new()
    Drequire("game.equipment.NewEquip.NewEquipListColorNumCell_ui"):create(ret)
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function NewEquipListColorNumCell:initView(idx )

    return true
end

function NewEquipListColorNumCell:refreshCell(info , idx)
	self.m_data = info
    self.ui.spr_Gold:setVisible(false)
    if tonumber(self.m_data) == 1 then
        self.ui.spr_Gold:setVisible(true)
    end
end

function NewEquipListColorNumCell:onEnter()
end

function NewEquipListColorNumCell:onExit()
end

function NewEquipListColorNumCell:onColorBtnClick(  )
    CCSafeNotificationCenter:postNotification(MSG_SCIENCE_LACKOF_RESOURCE, CCInteger:create(self.m_colorId))
end

-------------------------------------------- NewEquipListColorNumCell End --------------------------------------------

return NewEquipListColorNumCell
