local AllianceDuelDataComparisonCell =class("AllianceDuelDataComparisonCell",
    function()
        return cc.Layer:create()
    end
)

AllianceDuelDataComparisonCell.__index = AllianceDuelDataComparisonCell

function AllianceDuelDataComparisonCell:create(idx)
    local ret = AllianceDuelDataComparisonCell.new()
    require("game.AllianceDuel.AllianceDuelDataComparisonCell_ui"):create(ret)
    return ret
end

function AllianceDuelDataComparisonCell:refreshCell(info, idx)
    self.ui.m_lblNum1:setString(info.lnum)
    self.ui.m_lblNum2:setString(info.rnum)
    self.ui.m_lblTitle:setString(getLang(info.dialog))

    self.ui.m_progress1:setScaleX(math.min(1, tonumber(info.lnum)/info.max))
    self.ui.m_progress2:setScaleX(math.min(1, tonumber(info.rnum)/info.max))

    -- 战斗结果界面复用
    if info.leftName and info.rightName then
        self.ui.m_lblNum1:setString(info.leftName)
        self.ui.m_lblNum2:setString(info.rightName)
        self.ui.m_lblTitle:setString(info.dialog)
    end
end

function AllianceDuelDataComparisonCell:onEnterFrame()

end

function AllianceDuelDataComparisonCell:onEnter()
    
end

function AllianceDuelDataComparisonCell:onExit()
    
end

return AllianceDuelDataComparisonCell
