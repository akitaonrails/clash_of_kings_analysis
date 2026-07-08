local ChineseNewYearGuideView = class("ChineseNewYearGuideView", Drequire("game.FestivalActivities.FestivalActivitiesGuideView"))

local ccb_ui = "game.activity.ChineseNewYear.ChineseNewYearGuideView_ui"

function ChineseNewYearGuideView:create(infoTbl, callback)
	local node = ChineseNewYearGuideView.new(ccb_ui, infoTbl, callback)
	if node:initView() then return node end
end

function ChineseNewYearGuideView:initView()
	self.ui.m_nameLabel:setString(getLang("4250016")) -- 4250016=骑士
	return true
end

return ChineseNewYearGuideView