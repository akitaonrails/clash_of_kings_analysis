

local SevenDayTaskRewardIconCell= class("SevenDayTaskRewardIconCell", function()
	return cc.Layer:create()
end)

function SevenDayTaskRewardIconCell:create()
	local view = SevenDayTaskRewardIconCell.new()
	Drequire("game.SevenDayTask.view.SevenDayTaskRewardIconCell_ui"):create(view, 0)
	return view
end


function SevenDayTaskRewardIconCell:refreshCell(info, idx)
    if info then
        LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_rewardNode, 60)
    end
end

return SevenDayTaskRewardIconCell