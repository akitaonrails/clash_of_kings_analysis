local FesActInviteNewPlayerMissionCell = class("FesActInviteNewPlayerMissionCell", cc.Node)

function FesActInviteNewPlayerMissionCell:create(info)
	local node = FesActInviteNewPlayerMissionCell.new()
	Drequire("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerMissionCell_ui"):create(node, 0)
	if node:initNode(info) then
		return node
	end
end

function FesActInviteNewPlayerMissionCell:initNode(info)
	self:setData(info)
	return true
end

function FesActInviteNewPlayerMissionCell:setData(info)
	dump(info,"FesActInviteNewPlayerMissionCell:setData~~~~")
	self.m_activityId = info.activityId
	self.m_info = info.data
	self.ui.m_getBtn:setEnabled(false)
	if self.m_info.taskAlreadyReward == "1" then 
		self.ui.m_getBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("9401346"))
		self.ui.m_tipsSpr:setVisible(false)
	else
		if tonumber(self.m_info.taskProcessNum) < tonumber(self.m_info.taskTargetNum) then 
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("9700322"))
			self.ui.m_getBtn:setEnabled(true)
			self.ui.m_tipsSpr:setVisible(false)
		else
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("9700328"))
			self.ui.m_getBtn:setEnabled(true)
			self.ui.m_tipsSpr:setVisible(true)
		end
	end

	self.ui.m_numLabel:setString(self.m_info.taskProcessNum .. "/" .. self.m_info.taskTargetNum)
	local task_dialog = CCCommonUtilsForLua:getPropByIdGroup("bind_tasks", self.m_info.taskId, "task_dialog")
	self.ui.m_titleLabel:setString(getLang(task_dialog))
	self:setReward(self.m_info.rewardId, true)
end

function FesActInviteNewPlayerMissionCell:setReward( rewardId, requestFromServer )
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        self.ui:setTableViewDataSource("m_listView", rewardData)
    elseif requestFromServer then
        -- self.m_requestedRewardId = rewardId
        GlobalData:call("requestRewardData", rewardId)
    end
end

function FesActInviteNewPlayerMissionCell:onEnter(  )
	local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end
        if self.m_info.rewardId and self.m_info.rewardId == rewardId then
            self:setReward(rewardId, false)
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end
function FesActInviteNewPlayerMissionCell:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FesActInviteNewPlayerMissionCell:onClickGetBtn(  )
	if tonumber(self.m_info.taskProcessNum) < tonumber(self.m_info.taskTargetNum) then
		local goType = tonumber(CCCommonUtilsForLua:getPropByIdGroup("bind_tasks", self.m_info.taskId,"task_go_type"))
		if goType == nil then		    
			local shareId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para1")
			local shareCtr = require("game.FestivalActivities.FestivalActivitiesShareController").getInstance()
			shareCtr:setActityAndShardId(self.m_activityId,shareId)
			shareCtr:showShareView()
			return
		end
	    local goItemId = CCCommonUtilsForLua:getPropByIdGroup("bind_tasks", self.m_info.taskId,"task_go")
	    PopupViewController:call("removeAllPopupView")
	    CCCommonUtilsForLua.jumpToTarget(goType, goItemId)
	else
		local inviteNewPlayerCtl = require("game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerController").getInstance()
		inviteNewPlayerCtl:reqReward(self.m_activityId, self.m_info.taskId)
	end
end
return FesActInviteNewPlayerMissionCell