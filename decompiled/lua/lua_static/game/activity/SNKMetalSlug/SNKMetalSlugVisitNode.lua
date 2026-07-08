local SNKMetalSlugVisitNode = class("SNKMetalSlugVisitNode", Drequire("game.FestivalActivities.FestivalActivitiesVisitNode"))

local ccb_ui = "game.activity.SNKMetalSlug.SNKMetalSlugVisitNode_ui"

function SNKMetalSlugVisitNode:create(actId)
	local node = SNKMetalSlugVisitNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function SNKMetalSlugVisitNode:initNode()
	return true
end

return SNKMetalSlugVisitNode