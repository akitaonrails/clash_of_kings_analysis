local FestivalActivitiesRecruitmentCountCell = class("FestivalActivitiesRecruitmentCountCell", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentCountCell_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentCountCell_v2_ui"
end

function FestivalActivitiesRecruitmentCountCell:create(activityId, info)
	local node = FestivalActivitiesRecruitmentCountCell.new()
	Drequire(default_ccb_ui):create(node, 0)
	if node:initNode(activityId, info)then
		return node
	end
end

function FestivalActivitiesRecruitmentCountCell:initNode(activityId, info)
	self:setData(activityId, info)

	return true
end

function FestivalActivitiesRecruitmentCell:setData(activityId, info)
	self.m_activityId = activityId
	self.m_info = info

	self:updateUI()
end

function FestivalActivitiesRecruitmentCell:onEnter()
	
end

function FestivalActivitiesRecruitmentCell:onExit()
end

function FestivalActivitiesRecruitmentCell:updateUI()
	self.ui.m_titleLabel:setString("")
	
end