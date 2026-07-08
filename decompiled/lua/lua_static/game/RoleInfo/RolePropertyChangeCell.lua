--[[
    RolePropertyChangeCell
    领主详情-军事能力-界面
]]

local RolePropertyChangeCell = class("RolePropertyChangeCell", cc.Layer)

function RolePropertyChangeCell:create()
    local view = RolePropertyChangeCell.new()
    Drequire("game.RoleInfo.RolePropertyChangeCell_ui"):create(view)
    if view:initView() then
        return view
    end
    return false
end

function RolePropertyChangeCell:ctor()

end

function RolePropertyChangeCell:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    tolua.cast(self.ui.m_progressBlue, "cc.ProgressTimer")
    tolua.cast(self.ui.m_progressRed, "cc.ProgressTimer")
    tolua.cast(self.ui.m_progressGreen, "cc.ProgressTimer")
    return true
end

function RolePropertyChangeCell:refreshCell(cellInfo, idx)
    self.m_idx = idx
    self.m_cellInfo = cellInfo
    -- dump(self.m_cellInfo, "self.m_cellInfo")

    self.ui.m_nameTxt:setString(getLang(self.m_cellInfo.effort_name))
    self.ui.m_dataTxt:setString(string.format("%.1f%%/%.1f%%", self.m_cellInfo.new_sum_cur, self.m_cellInfo.sum_max))

    local delta = self.m_cellInfo.new_sum_cur - self.m_cellInfo.old_sum_cur
    local delta_str = ""
    if delta > 0 then
        delta_str = string.format("+%.1f%%", delta)
        self.ui.m_deltaSprite:setVisible(true)
        self.ui.m_deltaSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "new_crown_up.png"))
        self.ui.m_deltaTxt:setColor(cc.c3b(0, 255, 0))
    elseif delta < 0 then
        delta_str = string.format("%.1f%%", delta)
        self.ui.m_deltaSprite:setVisible(true)
        self.ui.m_deltaSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "new_crown_down.png"))
        self.ui.m_deltaTxt:setColor(cc.c3b(255, 0, 0))
    else
        delta_str = "+0%"
        self.ui.m_deltaSprite:setVisible(false)
        self.ui.m_deltaTxt:setColor(cc.c3b(255, 255, 255))
    end
    self.ui.m_deltaTxt:setString(delta_str)

    if self.m_cellInfo.old_sum_cur > self.m_cellInfo.new_sum_cur then
        self.ui.m_progressBlue:setPercentage(self.m_cellInfo.new_sum_cur/self.m_cellInfo.sum_max*100)
        self.ui.m_progressRed:setVisible(true)
        self.ui.m_progressRed:setPercentage(self.m_cellInfo.old_sum_cur/self.m_cellInfo.sum_max*100)
        self.ui.m_progressGreen:setVisible(false)
    elseif self.m_cellInfo.old_sum_cur < self.m_cellInfo.new_sum_cur then
        self.ui.m_progressBlue:setPercentage(self.m_cellInfo.old_sum_cur/self.m_cellInfo.sum_max*100)
        self.ui.m_progressRed:setVisible(false)
        self.ui.m_progressGreen:setVisible(true)
        self.ui.m_progressGreen:setPercentage(self.m_cellInfo.new_sum_cur/self.m_cellInfo.sum_max*100)
    else
        self.ui.m_progressBlue:setPercentage(self.m_cellInfo.new_sum_cur/self.m_cellInfo.sum_max*100)
        self.ui.m_progressRed:setVisible(false)
        self.ui.m_progressGreen:setVisible(false)
    end
end

function RolePropertyChangeCell:onEnter()

end

function RolePropertyChangeCell:onExit()

end

return RolePropertyChangeCell
