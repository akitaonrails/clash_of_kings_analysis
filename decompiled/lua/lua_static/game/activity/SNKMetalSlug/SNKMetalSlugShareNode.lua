local SNKMetalSlugShareNode = class("SNKMetalSlugShareNode", Drequire("game.FestivalActivities.FestivalActivitiesShareNode"))

local ccb_ui = "game.activity.SNKMetalSlug.SNKMetalSlugShareNode_ui"

function SNKMetalSlugShareNode:create(actId)
	local node = SNKMetalSlugShareNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function SNKMetalSlugShareNode:initNode()
	return true
end

return SNKMetalSlugShareNode