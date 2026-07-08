local PVETouchTipsCell = class("PVETouchTipsCell", function()
        return cc.Layer:create()
    end
)

PVETouchTipsCell.__index = PVETouchTipsCell

function PVETouchTipsCell:create(idx)
    local ret = PVETouchTipsCell.new()
    require("game.PVE2023.PVERole.PVETouchTipsCell_ui"):create(ret)

    return ret
end

function PVETouchTipsCell:refreshCell(info, idx)
    self.ui.m_node1:setVisible(info[1] == 1)
    self.ui.m_node2:setVisible(info[1] == 2 or info[1] == 4)
    self.ui.m_node3:setVisible(info[1] == 3)
    self.cellType = info[1]
    self.cdTime = 0
    
    if info[1] == 1 then
        self.ui.m_lblTitle:setString(getLang(info[2]))
    elseif info[1] == 2 then
        self.ui.m_pMarquee:setString(getLang(info[2]))
        if info[4] then
            self.ui.m_lblContent:setString(info[3])
        else
            self.ui.m_lblContent:setString(CC_CMDITOA(atoi(info[3])))
        end
    elseif info[1] == 4 then -- 特殊类型，倒计时
        self.cdTime = info[3]
        self.dialogId = info[2]
        self:onUpdateTime(1)
    else
        self.ui.m_pMarquee3:setString(getLang(info[2]))
    end
end

function PVETouchTipsCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onUpdateTime(dt) end, 1, false)
end

function PVETouchTipsCell:onExit()
    if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
end

function PVETouchTipsCell:onUpdateTime(t)
    if self.cellType 
    and self.cdTime 
    and self.cellType == 4 
    and self.cdTime > 0 then
        local now = WorldController:call("getInstance"):call("getTime")
		local timeLeft = math.max(0, self.cdTime - now)
		if timeLeft > 0 then
            self.ui.m_pMarquee:setString(getLang(self.dialogId, CC_SECTOA(timeLeft/1000)))
		else
			self.ui.m_pMarquee:setString("")
		end
    end
end

return PVETouchTipsCell
