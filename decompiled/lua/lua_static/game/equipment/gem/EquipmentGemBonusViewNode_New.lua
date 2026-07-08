local EquipmentGemBonusViewNode_New = class("EquipmentGemBonusViewNode_New",
    function()
        return cc.Layer:create()
    end
)
EquipmentGemBonusViewNode_New.__index = EquipmentGemBonusViewNode_New

function EquipmentGemBonusViewNode_New:create()
    local ret = EquipmentGemBonusViewNode_New.new()
	Drequire("game.equipment.gem.EquipmentGemBonusViewNode_New_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function EquipmentGemBonusViewNode_New:initView()
    return true
end

function EquipmentGemBonusViewNode_New:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function EquipmentGemBonusViewNode_New:refreshNode(data, idx)
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end

    self.ui.m_content:removeAllChildren()
    local height = 50
    local height2 = (#data - 1) * 40
    local size = self:getContentSize()
    local totalHeight = height + height2
    self:setContentSize(cc.size(size.width, totalHeight))
    self.ui.m_bg:setContentSize(cc.size(size.width, height2))
    self.m_data = data
    self.m_index = 1
    self.m_totalHeight = totalHeight
    self:createCell()
    if self.m_index < #self.m_data then
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:createCell() end, 0.01, false)
    end
end

function EquipmentGemBonusViewNode_New:createCell()
    local data = self.m_data
    local max = math.min(self.m_index + 1, #data)
    local totalHeight = self.m_totalHeight
    for i=self.m_index,max do
        local cell = Drequire("game.equipment.gem.EquipmentGemBonusViewCell_New"):create()
        cell:refreshCell(self.m_data[i], i) 
        totalHeight = totalHeight - cell:getCellHeight()
        cell:setPositionY(totalHeight)
        self.ui.m_content:addChild(cell)
    end
    self.m_index = max + 1
    self.m_totalHeight = totalHeight
    if max >= #data and self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

return EquipmentGemBonusViewNode_New
