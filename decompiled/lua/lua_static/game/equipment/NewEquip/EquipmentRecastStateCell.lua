local EquipmentRecastAutoCell = Drequire("game.equipment.NewEquip.EquipmentRecastAutoCell")

local EquipmentRecastStateCell = class("EquipmentRecastStateCell", function()
    return cc.Layer:create()
end)

function EquipmentRecastStateCell:create(info, idx, view)
    local cell = EquipmentRecastStateCell.new()
    Drequire("game.equipment.NewEquip.EquipmentRecastStateCell_ui"):create(cell)
    if cell:initView(info, idx, view) == false then
      return nil
    end
    return cell
end

function EquipmentRecastStateCell:initView(info, idx, view)
    self.m_view = view
    self.ui.m_lButton1:setSwallowsTouches(true)
    self:refreshCell(info, idx)
    return true
end

function EquipmentRecastStateCell:refreshCell(info, idx)
    EquipmentRecastAutoCell.refreshCell(self, info)
    -- self.ui.m_lSelectSprite:setVisible(self.m_view.m_selectId == info.dialog1)
    self.m_isSelect = self.m_view.m_selectId == info.dialog1
    local str = "chongzhu_btn_bg.png"
    if self.m_isSelect then
        str = "chongzhu_btn_bg_liang.png"
    end
    self.ui.m_bg2:setSpriteFrame(CCLoadSprite:call("loadResource", str))
    if self.m_isSelect then
        EquipmentRecastAutoCell.refreshCellColor(self, info, true)
    end
end

function EquipmentRecastStateCell:onLButtonClick()
    self.m_view:onSelect(self.m_data.dialog1, not self.m_isSelect) 
end


return EquipmentRecastStateCell