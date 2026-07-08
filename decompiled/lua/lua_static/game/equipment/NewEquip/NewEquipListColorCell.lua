-------------------------------------------- NewEquipListColorCell Start --------------------------------------------
local NewEquipListColorCell = class("NewEquipListColorCell", function()
    return cc.Layer:create()
end)

function NewEquipListColorCell:create(idx)
    local ret = NewEquipListColorCell.new()
    Drequire("game.equipment.NewEquip.NewEquipListColorCell_ui"):create(ret)
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function NewEquipListColorCell:initView(idx )

    return true
end

function NewEquipListColorCell:refreshCell(info , idx)
	self.m_data = info
    self.m_colorId = self.m_data
    self.ui.spr_White:setVisible(false)
    self.ui.spr_Green:setVisible(false)
    self.ui.spr_Blue:setVisible(false)
    self.ui.spr_Purple:setVisible(false)
    self.ui.spr_Red:setVisible(false)
    self.ui.spr_Gold:setVisible(false)
    local spr = nil
    if self.m_colorId == colorState.ColorWhite then
        self.ui.spr_White:setVisible(true)
        spr = self.ui.spr_White
    elseif self.m_colorId == colorState.ColorGreen then
        self.ui.spr_Green:setVisible(true)
        spr = self.ui.spr_Green
    elseif self.m_colorId == colorState.ColorBlue then
        self.ui.spr_Blue:setVisible(true)
        spr = self.ui.spr_Blue
    elseif self.m_colorId == colorState.ColorPurple then
        self.ui.spr_Purple:setVisible(true)
        spr = self.ui.spr_Purple
    elseif self.m_colorId == colorState.ColorRed then
        self.ui.spr_Red:setVisible(true)
        spr = self.ui.spr_Red
    elseif self.m_colorId == colorState.ColorGold then
        self.ui.spr_Gold:setVisible(true)
        spr = self.ui.spr_Gold
    end
    spr:setOpacity(150)
    spr:setTag(1)
	if self.m_data then
	    
	end

    -- local sprName = "diamond_white.png"
    -- if self.m_colorId == Color.GREEN then
    --     sprName = "diamond_green.png"
    -- elseif self.m_colorId == Color.BLUE then
    --     sprName = "diamond_blue.png"
    -- elseif self.m_colorId == Color.PURPLE then
    --     sprName = "diamond_purple.png"
    -- elseif self.m_colorId == Color.ORANGE then
    --     sprName = "diamond_red.png"
    -- elseif self.m_colorId == Color.GOLDEN then
    --     sprName = "diamond_yellow.png"
    -- end
    -- local spr = CCLoadSprite:call("createSprite", sprName)
    -- spr:setOpacity(150)
    -- self.ui.m_pNode12:removeAllChildren()
    -- self.ui.m_pNode12:addChild(spr)
    -- spr:setTag(1)
    -- self:setData(color, 0)
    return true



end

function NewEquipListColorCell:setSelected( data )
    local intObj = tolua.cast(data, "CCInteger")
    local color = intObj:getValue() 
    if color == self.m_colorId then
        self.ui.m_pNode12:getChildByTag(1):setOpacity(255)
    else
        self.ui.m_pNode12:getChildByTag(1):setOpacity(150)
    end
end

function NewEquipListColorCell:onEnter()
    registerScriptObserver(self, self.setSelected, "NEWEQUIP_COLOR_CLICKED")
end

function NewEquipListColorCell:onExit()
    unregisterScriptObserver(self, "NEWEQUIP_COLOR_CLICKED")
end

function NewEquipListColorCell:onColorBtnClick(  )
    CCSafeNotificationCenter:postNotification("NEWEQUIP_COLOR_CLICKED", CCInteger:create(tonumber(self.m_colorId)))
end

-------------------------------------------- NewEquipListColorCell End --------------------------------------------

return NewEquipListColorCell
