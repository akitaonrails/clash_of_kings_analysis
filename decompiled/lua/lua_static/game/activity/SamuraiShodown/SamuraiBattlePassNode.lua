local SamuraiBattlePassNode = class("SamuraiBattlePassNode", Drequire("game.FestivalActivities.FestivalActivitiesBattlePassNode"))

local ccb_ui = "game.activity.SamuraiShodown.SamuraiBattlePassNode_ui"

function SamuraiBattlePassNode:create(actId)
    local node = SamuraiBattlePassNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function SamuraiBattlePassNode:initNode()
	self.ui.m_bgNode:removeAllChildren()
	local adPath = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
    local bg = CCLoadSprite:createSprite(string.format("%s.png", adPath))
	self.ui.m_bgNode:addChild(bg)
	return true
end

return SamuraiBattlePassNode