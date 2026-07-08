--[[ 
	章节任务奖励单元格
	2019.5.8	Awen
 ]]

local ChapterRewardIconCell = class("ChapterRewardIconCell", function() return cc.Layer:create() end )

function ChapterRewardIconCell:create()
	local view = ChapterRewardIconCell.new()
	require("game.chapter.ChapterRewardIconCell_ui"):create(view)
	return view
end

function ChapterRewardIconCell:refreshCell(info, idx)
	-- dump(info,"ChapterRewardIconCell:refreshCell")
	LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_nodeIcon, 80, nil, nil, nil, true)
	self.ui.m_labelCount:setString('x'..(info.value.count or info.value.num))
end

return ChapterRewardIconCell