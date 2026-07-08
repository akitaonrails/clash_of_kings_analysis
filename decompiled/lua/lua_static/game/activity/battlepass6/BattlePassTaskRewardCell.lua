--[[ 
	领主试炼任务奖励单元格
    2019.8.30   Awen
 ]]

local BattlePassTaskRewardCell = class("BattlePassTaskRewardCell", function() return cc.Layer:create() end )

function BattlePassTaskRewardCell:create()
	local view = BattlePassTaskRewardCell.new()
	require("game.activity.battlepass6.BattlePassTaskRewardCell_ui"):create(view)
	return view
end

function BattlePassTaskRewardCell:refreshCell(info, idx)
	LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_nodeIcon, 80, nil, nil, nil, true)
	self.ui.m_labelCount:setString('x'..(info.value.count or info.value.num))
end

return BattlePassTaskRewardCell