local PlayerBuffCell = class("PlayerBuffCell",
    function()
        return cc.Layer:create()
    end
)

PlayerBuffCell.__index = PlayerBuffCell

function PlayerBuffCell:create(data)
    local ret = PlayerBuffCell.new()
	Drequire("game.TimeLimitBuff.PlayerBuffCell_ui"):create(ret)
	if ret:initView(data) then
		return ret
    end
    return nil
end

function PlayerBuffCell:initView(data)

    self:setData(data)
    return true
end

function PlayerBuffCell:setData(data)
    self.type = data.type
    self.m_endTime = 0
    self.ui.m_node1:setVisible(self.type == 1)
    self.ui.m_node2:setVisible(self.type == 2)
    self.ui.m_node3:setVisible(self.type == 3)
    self.height = 46
    if self.type == 1 then -- 标题cell
        self.height = 46
        self.ui.m_lbl1:setString(getLang(data.txt))
    elseif self.type == 2 then -- buffcell
        self.height = 102
        local sficon = CCLoadSprite:call("getSF", data.icon .. ".png")
        if sficon then
            self.ui.m_sprIcon:setSpriteFrame(sficon)
        end
        self.ui.m_lbl2_1:setString(getLang(data.txt1))
        self.ui.m_lbl2_2:setString(getLang(data.txt2))
        if atoi(data.txt3) > 0 then
            self.ui.m_lbl2_3:setString(data.txt3)
            if data.effectType == "1" then
                self.ui.m_lbl2_2:setString(getLang(data.txt2, data.txt3))
                self.ui.m_lbl2_3:setString(data.txt3 .. "%")
            end
        else
            self.ui.m_lbl2_3:setString("")
        end
        self.m_endTime = data.endTime or 0
    elseif self.type == 3 then -- 文本段cell
        self.ui.m_lbl3:setString(getLang(data.txt))
        self.height = self.ui.m_lbl3:getContentSize().height + 20
        if self.height > 100 then 
            self.ui.m_spr9_3:setContentSize(cc.size(556, self.height))
            self.ui.m_nodeIcon3:setPositionY(self.height/2)
            self.ui.m_lbl3:setPositionY(self.height-10)
        end
        self.height = self.height + 2
    end    
end

function PlayerBuffCell:getHeight()
    return self.height 
end

function PlayerBuffCell:updateTime(t)
    local now = WorldController:call("getInstance"):call("getTime")
    if self.m_endTime and atoi(self.m_endTime) > now then
        local leftTime = atoi(self.m_endTime) - now
		self.ui.m_lbl2_4:setString(CC_SECTOA(leftTime/1000))
	end
end

function PlayerBuffCell:onEnter()
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))   
end

function PlayerBuffCell:onExit()
    if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

return PlayerBuffCell
