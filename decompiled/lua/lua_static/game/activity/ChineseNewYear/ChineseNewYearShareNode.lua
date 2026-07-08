local ChineseNewYearShareNode = class("ChineseNewYearShareNode", Drequire("game.FestivalActivities.FestivalActivitiesShareNode"))

local ccb_ui = "game.activity.ChineseNewYear.ChineseNewYearShareNode_ui"

function ChineseNewYearShareNode:create(actId)
	local node = ChineseNewYearShareNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function ChineseNewYearShareNode:initNode()
	self.ui.m_talkPopBG:setFlippedX(true)
	return true
end

return ChineseNewYearShareNode