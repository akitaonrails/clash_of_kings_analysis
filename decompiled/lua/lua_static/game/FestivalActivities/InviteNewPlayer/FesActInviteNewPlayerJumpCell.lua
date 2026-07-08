local FesActInviteNewPlayerJumpCell = class("FesActInviteNewPlayerJumpCell", cc.Node)

function FesActInviteNewPlayerJumpCell:create()
	local node = FesActInviteNewPlayerJumpCell.new()
	Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerJumpCell_ui"):create(node, 0)
	if node:initNode() then
		return node
	end
end

function FesActInviteNewPlayerJumpCell:initNode()
    self.ctrlTbl = require("game.WelfareIntegrate.WelfareIntegrateMainController").getAvailableCtrlTbl()
    -- dump(ctrlTbl, " self.ctrlTbl is: ")

    self.ui:setTableViewDataSource("m_headTableView", self.ctrlTbl)
	return true
end


function FesActInviteNewPlayerJumpCell:onEnter(  )

end
function FesActInviteNewPlayerJumpCell:onExit(  )
end


return FesActInviteNewPlayerJumpCell
