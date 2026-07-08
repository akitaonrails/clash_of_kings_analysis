local NewEquipMentCreateColorCell = class("NewEquipMentCreateColorCell", function()
    return cc.Layer:create()
end)
Color = {
	WHITE = 1,
	GREEN = 2,
	BLUE = 3,
	PURPLE = 4,
	ORANGE = 5,
	GOLDEN = 6,
}
function NewEquipMentCreateColorCell:create(color)
	-- MyPrint("NewEquipMentCreateColorCell:create",color)
    local ret = NewEquipMentCreateColorCell:new()
    Drequire("game.equipment.NewEquip.NewEquipMentCreateColorCell_ui"):create(ret)
    if ret:initView(color) == false then
    	return nil
    end
    return ret
end

-- function NewEquipMentCreateColorCell:initView( color )
-- 	return true
-- end

function NewEquipMentCreateColorCell:initView( color )
	-- MyPrint("NewEquipMentCreateColorCell:initView",color)
	self.m_color = color
	-- self:setContentSize(103, 55)
	local sprName = "diamond_white.png"
	if color == Color.GREEN then
		sprName = "diamond_green.png"
	elseif color == Color.BLUE then
		sprName = "diamond_blue.png"
	elseif color == Color.PURPLE then
		sprName = "diamond_purple.png"
	elseif color == Color.ORANGE then
		sprName = "diamond_red.png"
	elseif color == Color.GOLDEN then
		sprName = "diamond_yellow.png"
	end
	local spr = CCLoadSprite:call("createSprite", sprName)
	spr:setOpacity(150)
	self.ui.m_sprNode:removeAllChildren()
	self.ui.m_sprNode:addChild(spr)
	spr:setTag(1)
	self:setData(color, 0)
	return true
end
function NewEquipMentCreateColorCell:setData( color, num )
	-- MyPrint("NewEquipMentCreateColorCell:setData", color, num )
	if self.m_color ~= color then
		return
	end
	self.m_num = num
	local tmp = ""
	self.ui.m_numLabel:setString(tmp .. string.format("%.2f", tonumber(self.m_num)) .. "%")
	-- MyPrint("NewEquipMentCreateColorCell setstring over!!")
end

function NewEquipMentCreateColorCell:isTouchIn( x, y )
	if isTouchInside(self.ui.m_touchNode,x,y) then 
		return true
	else 
		return false
	end

end

function NewEquipMentCreateColorCell:setSelected()
	-- MyPrint("NewEquipMentCreateColorCell:setSelected", self.m_color)
	self.ui.m_sprNode:getChildByTag(1):setOpacity(255)
end

function NewEquipMentCreateColorCell:setNotSelected()
	self.ui.m_sprNode:getChildByTag(1):setOpacity(150)
end
return NewEquipMentCreateColorCell