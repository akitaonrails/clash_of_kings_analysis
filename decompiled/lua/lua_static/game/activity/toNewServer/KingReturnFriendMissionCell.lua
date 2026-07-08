local KingReturnFriendMissionCell = class("KingReturnFriendMissionCell",
	function()
		return cc.Layer:create()
	end
)
local iconCellWidth = 90
function KingReturnFriendMissionCell:create(idx)
	local view = KingReturnFriendMissionCell.new()
	Drequire("game.activity.toNewServer.KingReturnFriendMissionCell_ui"):create(view, 0)
	return view
end

function KingReturnFriendMissionCell:refreshCell(info, idx)
	-- dump(info, "KingReturnFriendMissionCell:refreshCell~~~~")
	self.m_info = info
	self:setData()
	self:setReward(self.m_info.rewardId)
	self:setBtnState()
end


function KingReturnFriendMissionCell:setData(  )
	if self.m_info.gold_param then 
		local price = LuaController:call("getDollarString", "", self.m_info.gold_param)
		self.ui.m_titleLabel:setString(getLang(self.m_info.taskDialog, price ,self.m_info.taskTargetNum))
	else
	 	self.ui.m_titleLabel:setString(getLang(self.m_info.taskDialog, self.m_info.taskTargetNum))
	end
 	self.ui.m_progressLabel:setString(getLang("176035", tostring(math.min(tonumber(self.m_info.taskProcessNum), tonumber(self.m_info.taskTargetNum))), self.m_info.taskTargetNum))
end

function KingReturnFriendMissionCell:setReward( rewardId)
    local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        self.ui:setTableViewDataSource("m_listTableView", rewardData)
    end
end

function KingReturnFriendMissionCell:setBtnState(  )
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


function KingReturnFriendMissionCell:onEnter(  )
	local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end
        if self.m_info.rewardId and self.m_info.rewardId == rewardId then
            self:setReward(rewardId)
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

end

function KingReturnFriendMissionCell:onExit(  )
	-- unregisterScriptObserver(self, "refresh_recruit_reward")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function KingReturnFriendMissionCell:onGotoButtonClick()
	CCSafeNotificationCenter:postNotification("contect_friend")
end

function KingReturnFriendMissionCell:onClickRwdBtn(  )
	self.m_info.taskAlreadyReward = "1"
	self:setBtnState()
	-- local dict = CCDictionary:create()
 --    dict:setObject(CCString:create(self.m_info.taskId), "taskId")
	-- CCSafeNotificationCenter:postNotification("get_friend_mission_reward", dict)
	ToNewServerController.getInstance():getMissionBonus(self.m_info.taskId, true)
end

return KingReturnFriendMissionCell