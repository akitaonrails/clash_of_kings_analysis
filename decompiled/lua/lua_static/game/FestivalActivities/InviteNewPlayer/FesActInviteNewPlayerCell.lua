local FesActInviteNewPlayerCell = class("FesActInviteNewPlayerCell",
	function()
		return cc.Layer:create()
	end
)

function FesActInviteNewPlayerCell:create( idx )
	local node = FesActInviteNewPlayerCell.new()
	Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerCell_ui"):create(node, 0)
	return node
end

function FesActInviteNewPlayerCell:refreshCell(info, idx)
	dump(info,"FesActInviteNewPlayerCell:refreshCell~~~~~")
	if self.m_pic then self.m_pic:setVisible(false) end
	if self.m_codeCell then self.m_codeCell:setVisible(false) end
	if self.m_buyCodeCell then self.m_buyCodeCell:setVisible(false) end
	if self.m_bindRewardCell then self.m_bindRewardCell:setVisible(false) end
	if self.m_bindTaskTipsCell then self.m_bindTaskTipsCell:setVisible(false) end
	if self.m_bindTaskCell then self.m_bindTaskCell:setVisible(false) end
	if self.m_cell then self.m_cell:setVisible(false) end
	if self.m_jumpCell then self.m_jumpCell:setVisible(false) end
	if info.mType == "Pic" then
		if self.m_pic then 
			self.m_pic:setVisible(true)
		else
			self.m_pic = Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerPic"):create(info)
			self.ui.m_root:addChild(self.m_pic)
		end
	elseif info.mType == "BuyCode" then 
		if self.m_buyCodeCell then 
			self.m_buyCodeCell:setVisible(true)
		else
			self.m_buyCodeCell = Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerBuyCodeCell"):create(info)
			self.ui.m_root:addChild(self.m_buyCodeCell)
		end
	elseif info.mType == "BindReward" then 
		if self.m_bindRewardCell then 
			self.m_bindRewardCell:setVisible(true)
		else
			self.m_bindRewardCell = Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerRewardCell"):create(info.bindRewardId, info.parent)
			self.ui.m_root:addChild(self.m_bindRewardCell)
		end
	elseif info.mType == "BindTaskTips" then 
		if self.m_bindTaskTipsCell then 
			self.m_bindTaskTipsCell:setVisible(true)
		else
			self.m_bindTaskTipsCell = Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerMissionTipsCell"):create()
			self.ui.m_root:addChild(self.m_bindTaskTipsCell)
		end
	elseif info.mType == "BindTask" then 
		if self.m_bindTaskCell then 
			self.m_bindTaskCell:setVisible(true)
			self.m_bindTaskCell:setData(info)
		else
			self.m_bindTaskCell = Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerMissionCell"):create(info)
			self.ui.m_root:addChild(self.m_bindTaskCell)
		end
	elseif info.mType == "JumpCell" then
		if self.m_jumpCell then 
			self.m_jumpCell:setVisible(true)
		else
			self.m_jumpCell = Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerJumpCell"):create(info)
			self.ui.m_root:addChild(self.m_jumpCell)
		end
	end
end

return FesActInviteNewPlayerCell