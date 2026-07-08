local CallOfDragonGuideView = class("CallOfDragonGuideView", Drequire("game.FestivalActivities.FestivalActivitiesGuideView"))

local ccb_ui = "game.activity.CallOfDragon.CallOfDragonGuideView_ui"

function CallOfDragonGuideView:create(infoTbl, callback)
	local node = CallOfDragonGuideView.new(ccb_ui, infoTbl, callback)
	if node:initView() then return node end
end

function CallOfDragonGuideView:initView()
	self.ui.m_nameLabel:setString(getLang("4249960")) -- 4249960=巨龙
	return true
end

return CallOfDragonGuideView