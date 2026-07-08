local EquipmentGemBonusViewNode = class("EquipmentGemBonusViewNode",
    function()
        return cc.Layer:create()
    end
)
EquipmentGemBonusViewNode.__index = EquipmentGemBonusViewNode

function EquipmentGemBonusViewNode:create()
    local ret = EquipmentGemBonusViewNode.new()
	Drequire("game.equipment.gem.EquipmentGemBonusViewNode_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function EquipmentGemBonusViewNode:initView()
    return true
end

function EquipmentGemBonusViewNode:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function EquipmentGemBonusViewNode:refreshNode(data, idx)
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

function EquipmentGemBonusViewNode:createCell()
    local data = self.m_data
    local max = math.min(self.m_index + 1, #data)
    local totalHeight = self.m_totalHeight
    for i=self.m_index,max do
        local cell = Drequire("game.equipment.gem.EquipmentGemBonusViewCell"):create()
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

return EquipmentGemBonusViewNode
