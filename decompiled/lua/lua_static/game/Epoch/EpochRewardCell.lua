--[[
    EpochRewardCell
    纪元奖励Cell
]]

local EpochRewardCell = class("EpochRewardCell", cc.Layer)

function EpochRewardCell:create()
	local view = EpochRewardCell.new()
	Drequire("game.Epoch.EpochRewardCell_ui"):create(view)
	if view:initView() then
		return view
	end
end

function EpochRewardCell:initView()

    return true
end

function EpochRewardCell:refreshCell(cellInfo, idx)
    self.m_cellInfo = cellInfo

    -- 显示图标（带tip）
    self.ui.m_rewardNode:removeAllChildren()
    LibaoCommonFunc.createRewardItemInfo(self.m_cellInfo, self.ui.m_rewardNode, 90, nil, self.ui.m_iconNumLabel, nil, true)
end

function EpochRewardCell:onEnter()

end

function EpochRewardCell:onExit()

end

return EpochRewardCell