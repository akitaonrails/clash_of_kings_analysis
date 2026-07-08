local CallFriendsInvitationCell = class("CallFriendsInvitationCell", function()
    return cc.Layer:create()
end)

local callFriendsCtrl = require("game.activity.CallFriends.CallFriendsController").getInstance()

function CallFriendsInvitationCell:ctor()
    self.rewardNumSub = 0
end

function CallFriendsInvitationCell:create(idx)
    local ret = CallFriendsInvitationCell.new()
    Drequire("game.activity.CallFriends.CallFriendsInvitationCell_ui"):create(ret)
    return ret
end

function CallFriendsInvitationCell:refreshCell(info, idx)
    self.dataResource = info
    self.idx = idx
    self.taskType = info.taskType
    self.taskId = info.taskId
    self.ui.m_cellTitle:setString(info.taskTitle)
    local resTimes = tonumber(info.rewardCount) or 0
    self.ui.m_timesNum:setString(tostring(resTimes))

    -- 自适应调整标题两个装饰图标的位置
    local sprWidth = self.ui.m_pSprite1:getContentSize().width
    local distance = self.ui.m_pSprite2:getPositionX() - self.ui.m_pSprite1:getPositionX() - sprWidth
    local titleWidth = self.ui.m_cellTitle:getContentSize().width
    if titleWidth > distance then
        self.ui.m_pSprite1:setPositionX(self.ui.m_cellTitle:getPositionX() - titleWidth/2 - sprWidth/2)
        self.ui.m_pSprite2:setPositionX(self.ui.m_cellTitle:getPositionX() + titleWidth/2 + sprWidth/2)
    end
    self.ui.m_rewardBtn:setEnabled(true)
    
    if info.updateDotCallback then
        self.updateDotCallback = info.updateDotCallback
    end

    self.ui.m_maxNum:setVisible(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("9700328"))
    -- taskType判断
    -- 1 每个被邀请的玩家每日登陆后都能领取的奖励（必须付费）
    -- 2 每个被邀请玩家主堡等级达到指定的等级后都能领取的奖励
    -- 3 邀请人数奖励 只能领取一次，是count计数类型的任务
    if info.taskType == "1" then
        self.ui.m_disabledTip:setVisible(true)
        self.ui.m_helpBtn:setVisible(true)
        self.ui.m_timesLabel:setVisible(true)
        self.ui.m_timesNum:setVisible(true)
        --rewardCountMax为0表示整个领奖条件都没达到，不受此前是否领取了奖励的影响
        if tonumber(info.rewardCountMax) ~= 0 then
            self.ui.m_rewardBtn:setVisible(true)
            if tonumber(info.rewardCount) == 0 then
                self.ui.m_rewardBtn:setEnabled(false)
            end
            self.ui.m_maxLabel:setVisible(true)
            self.ui.m_maxLabel:setString(getLang("9700512"))
            self.ui.m_maxNum:setVisible(true)
            self.ui.m_maxNum:setString(tostring(info.rewardCountMax))
        else
            self.ui.m_rewardBtn:setVisible(false)
            self.ui.m_maxLabel:setVisible(false)
            self.ui.m_maxNum:setVisible(false)
            if not info.isHaveInvited then
                self.ui.m_disabledTip:setString(getLang("9700365"))
            else
                self.ui.m_disabledTip:setString(getLang("9700343"))
            end
        end
    elseif info.taskType == "2" then
        self.ui.m_helpBtn:setVisible(true)
        self.ui.m_timesLabel:setVisible(true)
        self.ui.m_timesNum:setVisible(true)
        if not info.isHaveInvited then
            self.ui.m_maxLabel:setVisible(false)
            self.ui.m_maxNum:setVisible(false)
            self.ui.m_rewardBtn:setVisible(false)
            self.ui.m_disabledTip:setVisible(true)
            self.ui.m_disabledTip:setString(getLang("9700365"))
        else
            self.ui.m_disabledTip:setVisible(false)
            self.ui.m_maxLabel:setVisible(true)
            self.ui.m_maxLabel:setString(getLang("9700513"))
            self.ui.m_maxNum:setVisible(true)
            self.ui.m_maxNum:setString(tostring(info.rewardCountMax))
            self.ui.m_rewardBtn:setVisible(true)
            if resTimes == 0 then
                self.ui.m_rewardBtn:setEnabled(false)
            else
                self.ui.m_rewardBtn:setEnabled(true)
            end
        end
    elseif info.taskType == "3" then
        self.ui.m_helpBtn:setVisible(false)
        self.ui.m_disabledTip:setVisible(false)
        self.ui.m_timesLabel:setVisible(false)
        self.ui.m_timesNum:setVisible(false)
        self.ui.m_maxLabel:setVisible(false)
        self.ui.m_rewardBtn:setVisible(true)
        if resTimes == 0 then
            self.ui.m_rewardBtn:setEnabled(false)
            if tonumber(info.rewardCountMax) ~= 0 then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("9700329"))
            end
        end
    end

    -- 调整最大领奖次数文本位置
    if self.ui.m_maxLabel:isVisible() and self.ui.m_maxNum:isVisible() then
        local distance = self.ui.m_maxLabel:getContentSize().width + self.ui.m_maxNum:getContentSize().width/2 + 5
        self.ui.m_maxNum:setPositionX(self.ui.m_maxLabel:getPositionX()+distance)
    end

    if info.rewardId ~= "" then
        self:setReward(info.rewardId, true)
    end
end

function CallFriendsInvitationCell:setReward(rewardId, beRequest)
    local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        for _,rewardInfo in pairs(rewardData) do
            rewardInfo["scale"] = 0.58
            rewardInfo["iconWidth"] = 100
            rewardInfo["posy"] = 80
        end
		self.ui:setTableViewDataSource("m_rewardList", rewardData)
	elseif beRequest then
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

function CallFriendsInvitationCell:onEnter()
    self.ui.m_timesLabel:setString(getLang("9700344"))
    -- self.ui.m_rewardBtn:setTitleForState(getLang("9700328"), cc.CONTROL_STATE_NORMAL)
    -- self.ui.m_rewardBtn:setTitleForState(getLang("9700328"), cc.CONTROL_STATE_HIGH_LIGHTED)
    -- self.ui.m_rewardBtn:setTitleForState(getLang("9700328"), cc.CONTROL_STATE_DISABLED)


    local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end
        if self.m_requestedRewardId and self.m_requestedRewardId == rewardId then
            self.m_requestedRewardId = ""
            self:setReward(rewardId)
        end
    end

    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.sendTaskReward, "MSG_Invitation_Task_Reward_Back")
end

function CallFriendsInvitationCell:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "MSG_Invitation_Task_Reward_Back")
end

function CallFriendsInvitationCell:cellSizeForTable(view, idx)
    if view == self.ui.m_rewardList then
        return 90, 90
    end
end

function CallFriendsInvitationCell:onClickReward()
    if tonumber(self.dataResource.rewardCount)<=0 then return
    else
        callFriendsCtrl:reqInvitationTaskReward(self.taskId)
    end
end

function CallFriendsInvitationCell:onClickHelp()
    local view = nil
    if self.taskType == "1" then
        view = Drequire("commonView.commonTipsView"):create({text = getLang("9700510")})
    elseif self.taskType == "2" then
        view = Drequire("commonView.commonTipsView"):create({text = getLang("9700511")})
    end
    PopupViewController:addPopupView(view)
end

function CallFriendsInvitationCell:sendTaskReward(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.infoDic.taskId ~= self.taskId then return end

    GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.rewardArray), true)
    self.dataResource.rewardCount = tbl.rewardCount
    -- if tonumber(self.dataResource.rewardCount) >= self.rewardNumSub then
    --     self.rewardNumSub = self.rewardNumSub + 1
        if callFriendsCtrl.dotCount1 > 0 then
            callFriendsCtrl.dotCount1 = callFriendsCtrl.dotCount1 - 1
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(callFriendsCtrl.activityId), "activityId")
            CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict) 
            self.updateDotCallback()
        end
        self:refreshCell(self.dataResource, self.idx)
    -- end
end

return CallFriendsInvitationCell