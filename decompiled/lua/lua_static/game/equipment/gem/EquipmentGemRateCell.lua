--[[ 
    装备宝石：挖掘概率单元格
    2021.3.12   Awen
 ]]
local EquipmentGemRateCell = class("EquipmentGemRateCell", function() return cc.Layer:create() end)

function EquipmentGemRateCell:create(data, idx)
    local ret = EquipmentGemRateCell.new()
    Drequire("game.equipment.gem.EquipmentGemRateCell_ui"):create(ret)
    ret:initView(data, idx)
    return ret
end

function EquipmentGemRateCell:initView(data, idx)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function EquipmentGemRateCell:refreshCell(data, idx)
    self.data = data
    if table.isNilOrEmpty(data.range) then
        self.ui.m_nodeRoot1:setVisible(false)
        self.ui.m_nodeRoot2:setVisible(true)
        self.ui.m_labelName:setString(getLang(data.title))
        self.ui.m_labelRate:setString(data.rate)
    else
        self.ui.m_nodeRoot1:setVisible(true)
        self.ui.m_nodeRoot2:setVisible(false)
        self.ui.m_labelTitle:setString(string.format("%s\t%.6f%%~%.6f%%", getLang(data.title), data.range[1], data.range[2]))
        self.ui.m_sprArrow:setRotation(data.isOpen and 0 or 270)
    end
end

function EquipmentGemRateCell:onTouchBegan(x, y)
    if table.isNilOrEmpty(self.data.range) == false then
        self.touchX = x
        self.touchY = y
        return isTouchInsideVis(self.ui.m_sprBg, x, y)
    end
    return false    
end

function EquipmentGemRateCell:onTouchMoved(x, y)
end

function EquipmentGemRateCell:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, self.touchX, self.touchY) and isTouchInsideVis(self.ui.m_sprBg, x, y) then
        if self.data.isOpen then
            CCSafeNotificationCenter:call("postNotification", "EquipmentGemRateDialog:refresh")       
        else
            CCSafeNotificationCenter:call("postNotification", "EquipmentGemRateDialog:refresh", CCInteger:create(self.data.index))       
        end
    end
end

return EquipmentGemRateCell