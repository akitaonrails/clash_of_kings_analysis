-- PVE玩家属性cell
local PVERoleAttributeCell = class("PVERoleAttributeCell", function()
        return cc.Layer:create()
    end
)

PVERoleAttributeCell.__index = PVERoleAttributeCell

function PVERoleAttributeCell:create(idx)
    local ret = PVERoleAttributeCell.new()
    require("game.PVE2023.PVERole.PVERoleAttributeCell_ui"):create(ret)
    registerTouchHandler(ret)
    ret:setTouchEnabled(true)
    ret:setSwallowsTouches(false)
    self.touchType = 0
    self.touchTime = 0

    return ret
end

function PVERoleAttributeCell:refreshCell(info, idx)
    self.data = info
    self.rootView = info.root
    self.talent = info.maxTalent
    self.talentConvert = info.talentConvert
    self.type = atoi(info.type)
    self.idx = idx+1
    self.ui.m_lbl2:setVisible(self.type == 1)
    self.ui.m_nodeUpgrade:setVisible(self.type == 2)
    self.ui.m_lbl1:setString(getLang(info.name))
    if self.type == 1 then
        self.ui.m_lbl2:setString(info.value)
        local attInfo = info.info
        if attInfo 
        and attInfo.num_type 
        and attInfo.num_show_type 
        and info.num then
            local figure = attInfo.num_type == "2" and "-" or "+"
            local percent = attInfo.num_show_type == "0" and "%" or ""
            self.ui.m_lbl2:setString(string.format("%s%s%s", figure, info.num, percent)) 
        end
    else
        self.ui.m_lbl3:setString(info.value)
        self.ui.m_lbl4:setString(info.valueAdd)
    end
end

function PVERoleAttributeCell:updateNumByType(type)
    local addValue = 0
    if type == 1 then
        local leftTalent = self.talent - (PVEDataCtl.tmpTalentAdd.atk + PVEDataCtl.tmpTalentAdd.def + PVEDataCtl.tmpTalentAdd.hp)
        if leftTalent == 0 then
            return 
        end
        if self.idx == 1 then
            PVEDataCtl.tmpTalentAdd.atk = PVEDataCtl.tmpTalentAdd.atk+1
            addValue = PVEDataCtl.tmpTalentAdd.atk
        elseif self.idx == 2 then
            PVEDataCtl.tmpTalentAdd.def = PVEDataCtl.tmpTalentAdd.def+1
            addValue = PVEDataCtl.tmpTalentAdd.def
        elseif self.idx == 3 then
            PVEDataCtl.tmpTalentAdd.hp = PVEDataCtl.tmpTalentAdd.hp+1
            addValue = PVEDataCtl.tmpTalentAdd.hp
        end
    else
        if self.idx == 1 then
            PVEDataCtl.tmpTalentAdd.atk = math.max(0, PVEDataCtl.tmpTalentAdd.atk-1)
            addValue = PVEDataCtl.tmpTalentAdd.atk
        elseif self.idx == 2 then
            PVEDataCtl.tmpTalentAdd.def = math.max(0, PVEDataCtl.tmpTalentAdd.def-1)
            addValue = PVEDataCtl.tmpTalentAdd.def
        elseif self.idx == 3 then
            PVEDataCtl.tmpTalentAdd.hp = math.max(0, PVEDataCtl.tmpTalentAdd.hp-1)
            addValue = PVEDataCtl.tmpTalentAdd.hp
        end
    end
    self.data.valueAdd = string.format("+%d%%", addValue*self.talentConvert)
    self.ui.m_lbl4:setString(self.data.valueAdd)
    if self.rootView then
        self.rootView:refreshTalentAdd(false)
    end
    -- gNotifierCenter:trigger("PVERoleInfoView:refreshTalentAdd")

end

function PVERoleAttributeCell:onEnterFrame()

end

function PVERoleAttributeCell:autoChange(dt)
    local now = WorldController:call("getInstance"):call("getTime")
    if now - self.touchTime > 500 and self.touchType > 0 then
        self:updateNumByType(self.touchType)
    end
end

function PVERoleAttributeCell:onEnter()
     
end

function PVERoleAttributeCell:onExit()
    if self.m_entry then
        unCommonScheduleScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

function PVERoleAttributeCell:resetEntry()
    if self.m_entry then
        unCommonScheduleScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

function PVERoleAttributeCell:setEntry()
    self.m_entry = commonScheduleScriptFunc(self, self.autoChange, 0.1)
end

function PVERoleAttributeCell:onTouchBegan(x, y)
    if self.type == 1 then 
        return false
    end
    self.touchType = 0
    self.touchTime = WorldController:call("getInstance"):call("getTime")
	if isTouchInside(self.ui.m_sprReduce, x, y) then
        self.ui.m_sprReduce:setScale(0.7)
        self.touchType = 2
        self:resetEntry()
        self:setEntry()
        return true
    elseif isTouchInside(self.ui.m_sprAdd, x, y) then
		self.ui.m_sprAdd:setScale(0.7)
        self.touchType = 1
        self:resetEntry()
        self:setEntry()
		return true
	end
	return false
end

function PVERoleAttributeCell:onTouchEnded(x, y)
    if self.type == 1 then 
        return false
    end

    local now = WorldController:call("getInstance"):call("getTime")
    
	if isTouchInside(self.ui.m_sprReduce, x, y) then
        self.ui.m_sprReduce:setScale(0.8)
        if now - self.touchTime < 500 then
            self:updateNumByType(2)
        end
        
    elseif isTouchInside(self.ui.m_sprAdd, x, y) then
		self.ui.m_sprAdd:setScale(0.8)
		if now - self.touchTime < 500 then
            self:updateNumByType(1)
        end
	end
    self:resetEntry()
    self.touchType = 0
    self.touchTime = 0
end

return PVERoleAttributeCell
