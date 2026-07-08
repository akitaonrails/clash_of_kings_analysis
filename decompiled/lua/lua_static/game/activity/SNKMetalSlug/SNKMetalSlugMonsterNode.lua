local SNKMetalSlugMonsterNode = class("SNKMetalSlugMonsterNode", Drequire("game.FestivalActivities.FestivalActivitiesMonsterNode"))

local ccb_ui = "game.activity.SNKMetalSlug.SNKMetalSlugMonsterNode_ui"

function SNKMetalSlugMonsterNode:create(actId)
	local node = SNKMetalSlugMonsterNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function SNKMetalSlugMonsterNode:initNode()
	return true
end

return SNKMetalSlugMonsterNode