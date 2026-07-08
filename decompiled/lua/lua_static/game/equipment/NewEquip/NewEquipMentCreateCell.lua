local NewEquipMentCreateCell = class("NewEquipMentCreateCell", function()
    return cc.Layer:create()
end)

function NewEquipMentCreateCell:create(idx)
    local ret = NewEquipMentCreateCell.new()
    Drequire("game.equipment.NewEquip.NewEquipMentCreateCell_ui"):create(ret)
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function NewEquipMentCreateCell:initView(idx )
    return true
end

function NewEquipMentCreateCell:refreshCell( info, idx )
	self.m_data = info
	self.ui.m_Label1:setString(self.m_data.dialog1)
	self.ui.m_Label2:setString(self.m_data.dialog2)
    if self.m_data.isRandom == true then
        self.ui.m_Label1:setColor(cc.c3b(69, 153, 248))
        self.ui.m_Label2:setColor(cc.c3b(69, 153, 248))
    else
        self.ui.m_Label1:setColor(cc.c3b(158, 130, 100))
        self.ui.m_Label2:setColor(cc.c3b(86, 229, 120))
    end
end

function NewEquipMentCreateCell:onEnter()
end

function NewEquipMentCreateCell:onExit()
end

return NewEquipMentCreateCell