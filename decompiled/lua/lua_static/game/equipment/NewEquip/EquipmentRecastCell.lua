local EquipmentRecastCell = class("EquipmentRecastCell", function()
    return cc.Layer:create()
end)

function EquipmentRecastCell:create(idx)
    local ret = EquipmentRecastCell.new()
    Drequire("game.equipment.NewEquip.EquipmentRecastCell_ui"):create(ret)
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function EquipmentRecastCell:initView(idx )
    return true
end

function EquipmentRecastCell:refreshCell( info, idx )
	self.m_data = info
    if self.m_data.arrow == true then 
        self.ui.m_arrowNode:setVisible(true)
        self.ui.m_infoNode:setVisible(false)
    else 
        -- self.ui.m_arrowSprite1:setVisible(false)
        -- self.ui.m_arrowSprite2:setVisible(false)
        self.ui.m_arrowNode:setVisible(false)
        self.ui.m_infoNode:setVisible(true)
        self.ui.m_Label1:setString(getLang(self.m_data.dialog1))
        self.ui.m_Label2:setString(tostring(self.m_data.dialog2))
        if self.m_data.libtype == 1 then
            self.ui.m_Label1:setColor(cc.c3b(86, 229, 120))
            self.ui.m_Label2:setColor(cc.c3b(86, 229, 120))
            self.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource",  "star1.png"))
        elseif self.m_data.libtype == 2 then 
            self.ui.m_Label1:setColor(cc.c3b(69, 153, 248))
            self.ui.m_Label2:setColor(cc.c3b(69, 153, 248))
            self.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource",  "star2.png"))
        elseif self.m_data.libtype == 3 then
            self.ui.m_Label1:setColor(cc.c3b(175, 73, 234))
            self.ui.m_Label2:setColor(cc.c3b(175, 73, 234))
            self.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "star3.png"))
        elseif self.m_data.libtype == 4 then
            self.ui.m_Label1:setColor(cc.c3b(232, 119, 31))
            self.ui.m_Label2:setColor(cc.c3b(232, 119, 31))
            self.ui.m_starSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "star4.png"))
            
        end

    end
    self.ui.m_img1:setVisible(idx%2 ~= 0)
    self.ui.m_img2:setVisible(idx%2 == 0)
    -- self.ui.m_img2:setColor(idx%2 == 0 and cc.c3b(0, 0, 0) or cc.c3b(255, 255, 255))
end

function EquipmentRecastCell:onEnter()
end

function EquipmentRecastCell:onExit()
end

return EquipmentRecastCell