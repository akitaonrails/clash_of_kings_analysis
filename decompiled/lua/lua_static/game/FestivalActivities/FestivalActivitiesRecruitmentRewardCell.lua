local FestivalActivitiesRecruitmentRewardCell = class("FestivalActivitiesRecruitmentRewardCell",
	function()
		return cc.Layer:create()
	end
)
local iconCellWidth = 90
function FestivalActivitiesRecruitmentRewardCell:create(idx)
	local view = FestivalActivitiesRecruitmentRewardCell.new()
	Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentRewardCell_ui"):create(view, 0)
	return view
end

function FestivalActivitiesRecruitmentRewardCell:refreshCell(info, idx)
	self.m_info = info
	self:setData()
	self:setReward(self.m_info.rewardId, true)
	self:setBtnState()
end


function FestivalActivitiesRecruitmentRewardCell:setData(  )
	if self.m_info.gold_param then 
        local price = LuaController:call("getDollarString", "", self.m_info.gold_param)
        self.ui.m_titleLabel:setString(getLang(self.m_info.taskDialog, price ,self.m_info.taskTargetNum))
    else
	 	self.ui.m_titleLabel:setString(getLang(self.m_info.taskDialog, self.m_info.taskTargetNum))
	end
 	self.ui.m_progressLabel:setString(getLang("176035", math.min(self.m_info.taskProcessNum, self.m_info.taskTargetNum), self.m_info.taskTargetNum))
end

function FestivalActivitiesRecruitmentRewardCell:setReward( rewardId, requestFromServer )
    local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        self.ui:setTableViewDataSource("m_listTableView", rewardData)
    elseif requestFromServer then
        self.m_requestedRewardId = rewardId
        GlobalData:call("requestRewardData", rewardId)
    end
end

function FestivalActivitiesRecruitmentRewardCell:setBtnState(  )
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("4250070"))
	if self.m_info.taskAlreadyReward == "1" then
		self.ui.m_rwdBtn:setVisible(true)
		self.ui.m_rwdBtn:setEnabled(false)
		self.ui.m_gotoBtn:setVisible(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_rwdBtn, getLang("101312"))
	else
		if tonumber(self.m_info.taskTargetNum) <= tonumber(self.m_info.taskProcessNum) then
			self.ui.m_rwdBtn:setVisible(true)
			self.ui.m_rwdBtn:setEnabled(true)
			self.ui.m_gotoBtn:setVisible(false)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_rwdBtn, getLang("105036"))
			
		else
			self.ui.m_gotoBtn:setVisible(true)
			self.ui.m_gotoBtn:setEnabled(true)
			self.ui.m_rwdBtn:setVisible(false)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_rwdBtn, getLang("105036"))
		end
	end
end


function FestivalActivitiesRecruitmentRewardCell:onEnter(  )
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

function FestivalActivitiesRecruitmentRewardCell:onExit(  )
	-- unregisterScriptObserver(self, "refresh_recruit_reward")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesRecruitmentRewardCell:onGotoButtonClick()
	CCSafeNotificationCenter:postNotification("contect_friend")
end

function FestivalActivitiesRecruitmentRewardCell:onClickRwdBtn(  )
	self.m_info.taskAlreadyReward = "1"
	if self.m_info.playerInfo and self.m_info.playerInfo.friendAwardNum then
		self.m_info.playerInfo.friendAwardNum = atoi(self.m_info.playerInfo.friendAwardNum) - 1
	end
	self:setBtnState()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.m_info.taskId), "taskId")
	CCSafeNotificationCenter:postNotification("get_recruitment_reward", dict)
end

return FestivalActivitiesRecruitmentRewardCell