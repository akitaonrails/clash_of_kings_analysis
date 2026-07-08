local ChristmasDayShareNode = class("ChristmasDayShareNode", Drequire("game.FestivalActivities.FestivalActivitiesShareNode"))

local ccb_ui = "game.activity.ChristmasDay.ChristmasDayShareNode_ui"

function ChristmasDayShareNode:create(actId)
	local node = ChristmasDayShareNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function ChristmasDayShareNode:initNode()
	self.ui.m_talkPopBG:setFlippedX(true)
	return true
end

return ChristmasDayShareNode