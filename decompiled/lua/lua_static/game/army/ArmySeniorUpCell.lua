-- 士兵高级进阶Cell
local ArmySeniorUpCell = class("ArmySeniorUpCell",
    function()
        return cc.Layer:create()
    end
)

ArmySeniorUpCell.__index = ArmySeniorUpCell

function ArmySeniorUpCell:create(data)
    local ret = ArmySeniorUpCell.new()
	Drequire("game.army.ArmySeniorUpCell_ui"):create(ret)
	if ret:initView(data) then
		return ret
    end
    return nil
end

function ArmySeniorUpCell:initView(data)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function ArmySeniorUpCell:refreshCell(data, idx)
    -- dump(data, "ArmySeniorUpCell:refreshCell", 10)
    self.ui.m_node1:setVisible(data.type == 1)
    self.ui.m_node2:setVisible(data.type == 2)
    self.ui.m_node3:setVisible(data.type == 3)
    if data.type == 1 then
        self.ui.m_lblDes1:setString(data.name1)
        self.ui.m_lblDes2:setString(data.name2)
        self.ui.m_sprNew:setVisible(data.name1 == "")
    elseif data.type == 2 then
        local str = data.first and string.format("Lv.%d", data.level) or "" 
        self.ui.m_lblDes3:setString(str)
        self.ui.m_lblDes4:setString(data.name)
    else
        self.ui.m_lblDes5:setString(data.name)
    end
end

function ArmySeniorUpCell:onEnter()
    
end

function ArmySeniorUpCell:onExit()
    
end

return ArmySeniorUpCell
