local FesActInviteNewPlayerMissionTipsCell = class("FesActInviteNewPlayerMissionTipsCell", cc.Node)

function FesActInviteNewPlayerMissionTipsCell:create()
	local node = FesActInviteNewPlayerMissionTipsCell.new()
	Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerMissionTipsCell_ui"):create(node, 0)
	if node:initNode() then
		return node
	end
end

function FesActInviteNewPlayerMissionTipsCell:initNode()
	return true
end


function FesActInviteNewPlayerMissionTipsCell:onEnter(  )

end
function FesActInviteNewPlayerMissionTipsCell:onExit(  )
end


return FesActInviteNewPlayerMissionTipsCell