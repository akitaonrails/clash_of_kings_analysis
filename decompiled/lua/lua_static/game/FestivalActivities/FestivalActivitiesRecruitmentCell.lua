local FestivalActivitiesRecruitmentCell = class("FestivalActivitiesRecruitmentCell", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentCell_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentCell_v2_ui"
end

function FestivalActivitiesRecruitmentCell:create(activityId, info)
	local node = FestivalActivitiesRecruitmentCell.new()
	Drequire(default_ccb_ui):create(node, 0)
	if node:initNode(activityId, info)then
		return node
	end
end

function FestivalActivitiesRecruitmentCell:initNode(activityId, info)
	self:setData(activityId, info)

	return true
end

function FestivalActivitiesRecruitmentCell:setData(activityId, info)
	self.m_activityId = activityId
	self.m_info = info

	self:updateUI()
end

function FestivalActivitiesRecruitmentCell:onEnter()
	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
		if self.m_requestedRewardId and self.m_requestedRewardId == rewardId then
			self.m_requestedRewardId = nil
			self:setReward(rewardId, false)
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesRecruitmentCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesRecruitmentCell:updateUI()
	-- 标题
	self.ui.m_titleLabel:setString(getLang(self.m_info.taskDialog, self.m_info.taskTargetNum))

	-- 奖励
	self:setReward(self.m_info.rewardId, true)

	-- 按钮
	if tonumber(self.m_info.taskAlreadyReward) == 1 then
		self.ui.m_rwdBtn:setEnabled(false)
		CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang("176038")) -- 176038=已领取
	elseif tonumber(self.m_info.taskProcessNum) >= tonumber(self.m_info.taskTargetNum) then
		self.ui.m_rwdBtn:setEnabled(true)
		CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang("176036")) -- 176036=领取奖励
	else
		self.ui.m_rwdBtn:setEnabled(false)
		CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang("176036")) -- 176036=领取奖励
	end

	-- 进度
	self.ui.m_progressLabel:setString(self.m_info.taskProcessNum .. "/" .. self.m_info.taskTargetNum)
end

function FestivalActivitiesRecruitmentCell:onClickRwdBtn()
	if tonumber(self.m_info.taskProcessNum) >= tonumber(self.m_info.taskTargetNum) then
		-- 领取奖励
		local recruitmentCtl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()
		recruitmentCtl:reqReward(self.m_activityId, self.m_info.taskId)
	end
end

function FestivalActivitiesRecruitmentCell:setReward(rewardId, requestFromServer)
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	elseif requestFromServer then
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

return FestivalActivitiesRecruitmentCell