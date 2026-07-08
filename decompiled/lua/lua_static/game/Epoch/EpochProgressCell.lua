--[[
    EpochProgressCell
    纪元进度条件Cell
]]

local EpochProgressCell = class("EpochProgressCell", cc.Layer)

function EpochProgressCell:create()
	local view = EpochProgressCell.new()
	Drequire("game.Epoch.EpochProgressCell_ui"):create(view)
	if view:initView() then
		return view
	end
end

function EpochProgressCell:initView()
    self.m_progressBar = cc.ProgressTimer:create(CCLoadSprite:createSprite("jiyuan_load.png"))
    self.m_progressBar:setType(kCCProgressTimerTypeRadial)
    self.m_progressBar:setPercentage(0)
    self.m_progressBar:setRotation(180)
    self.ui.m_progressNode:addChild(self.m_progressBar)
    return true
end

-- 百分比转换
function EpochProgressCell:convertPercent(realPercent)
    if realPercent <= 0 then
        return 0
    end

    if realPercent >= 100 then
        return 100
    end

    if realPercent < 1 then -- 防止太小看不见
        realPercent = 1
    end

    return 0.92 * realPercent + 4    -- 46/50 * realPercent + 4
end

function EpochProgressCell:refreshCell(cellInfo, idx)
    self.m_idx = idx
    self.m_cellInfo = cellInfo
    if self.m_cellInfo.curValue <= 0 or self.m_cellInfo.maxValue <= 0 then
        self.m_progressBar:setPercentage(0)
        self.ui.m_percentLabel:setString("0%")
    else
        local percent = self.m_cellInfo.curValue/self.m_cellInfo.maxValue*100
        if percent > 100 then
            percent = 100
        end

        -- percent过小（如1e-6），可能导致进度条显示错误
        self.m_progressBar:setPercentage(self:convertPercent(percent))
        self.ui.m_percentLabel:setString(string.format("%.1f%%", percent))
    end

    if self.m_cellInfo.curValue >= self.m_cellInfo.maxValue then
        self.ui.m_arriveIcon:setVisible(true)
    else
        self.ui.m_arriveIcon:setVisible(false)
    end

    if self.m_cellInfo.type == EPOCH_PROGRESS_TYPE.TASK then
        self.ui.m_descLabel:setString(getLang(self.m_cellInfo.desc, self.m_cellInfo.maxValue, self.m_cellInfo.param))
    else
        self.ui.m_descLabel:setString(getLang(self.m_cellInfo.desc, self.m_cellInfo.maxValue))
    end
end

function EpochProgressCell:onEnter()

end

function EpochProgressCell:onExit()

end

return EpochProgressCell