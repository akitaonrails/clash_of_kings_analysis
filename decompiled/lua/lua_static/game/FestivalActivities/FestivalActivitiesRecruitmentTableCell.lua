local FestivalActivitiesRecruitmentTableCell = class("FestivalActivitiesRecruitmentTableCell", cc.Layer)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentTableCell_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentTableCell_v2_ui"
end

function FestivalActivitiesRecruitmentTableCell:create(idx)
	local view = FestivalActivitiesRecruitmentTableCell.new()
	Drequire(default_ccb_ui):create(view, 0)
	return view
end

function FestivalActivitiesRecruitmentTableCell:refreshCell(info, idx)
	if self.m_btn then self.m_btn:setVisible(false) end
	if self.m_item then self.m_item:setVisible(false) end
	if self.m_cell then self.m_cell:setVisible(false) end
	if self.m_playerCount then self.m_playerCount:setVisible(false) end
	if info.mType == "Btn" then
		if self.m_btn then
			self.m_btn:setData()
			self.m_btn:setVisible(true)
		else
			self.m_btn = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentBtn"):create(info.parent, info.mInfo.activityId)
		end
		self.ui.m_root:addChild(self.m_btn)
	elseif info.mType == "Item" then
		if self.m_item then
			self.m_item:setData(info.mInfo.activityId, info.mInfo.luckyReturnType, info.mInfo.hasBind, info.mInfo.code, info.mInfo.friendServerId, info.mInfo.friendName)
			self.m_item:setVisible(true)
		else
			self.m_item = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentItem"):create(info.mInfo.activityId, info.mInfo.luckyReturnType, info.mInfo.hasBind, info.mInfo.code, info.mInfo.friendServerId, info.mInfo.friendName)
		end
		self.ui.m_root:addChild(self.m_item)
	elseif info.mType == "Cell" then
		if self.m_cell then
			self.m_cell:setData(info.mInfo.activityId, info.mInfo.info)
			self.m_cell:setVisible(true)
		else
			self.m_cell = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentCell"):create(info.mInfo.activityId, info.mInfo.info)
		end
		self.ui.m_root:addChild(self.m_cell)
	elseif info.mType == "PlayerCount" then
		if self.m_cell then
			self.m_cell:setData(info.mInfo.activityId, info.mInfo.info)
			self.m_cell:setVisible(true)
		else
			self.m_cell = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentCountCell"):create(info.mInfo.activityId, info.mInfo.info)
		end
		self.ui.m_root:addChild(self.m_cell)
	elseif info.mType == "Player" then
		if self.m_cell then
			self.m_cell:setData(info.mInfo.activityId, info.mInfo.info)
			self.m_cell:setVisible(true)
		else
			self.m_cell = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentCellNew"):create(info.mInfo.activityId, info.mInfo.info)
		end
		self.ui.m_root:addChild(self.m_cell)
	elseif info.mType == "NextReward" then
		dump(info,"NextReward~~~~")
		if self.m_cell then
			-- self.m_cell:setData(info.mInfo.activityId, info.mInfo.info)
			self.m_cell:setData(info.mInfo)
			self.m_cell:setVisible(true)
		else
			self.m_cell = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentNextRewardCell"):create(info.mInfo)
		end
		self.ui.m_root:addChild(self.m_cell)
	end
end

return FestivalActivitiesRecruitmentTableCell