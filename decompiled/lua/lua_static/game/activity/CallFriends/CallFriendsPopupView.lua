local CallFriendsPopupView = class("CallFriendsPopupView", function() 
    return PopupBaseView:create() 
end)

local callFriendsCtrl = require("game.activity.CallFriends.CallFriendsController").getInstance()

function CallFriendsPopupView:ctor(activityId)
    self.activityId = activityId
    callFriendsCtrl:initData(activityId)
    callFriendsCtrl:reqUIData()
    callFriendsCtrl:reqRebateScoreUiData()
    callFriendsCtrl:reqDailyMissionFriendData()
    self.isreqDailyMissionView = false
end

function CallFriendsPopupView:create(activityId)
    local view = CallFriendsPopupView.new(activityId)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    Drequire("game.activity.CallFriends.CallFriendsPopupView_ui"):create(view, 0)
    if view:initView() then return view end
end

function CallFriendsPopupView:initView()
    self.m_viewType = 1
    self.ui.m_tab2View:setVisible(false)
    self.ui.m_tab3View:setVisible(false)
    self.ui.m_tabBtn1:setEnabled(false)
    self.ui.m_tabBtn2:setEnabled(true)
    self.ui.m_tabBtn3:setEnabled(true)
    -- 页签名
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn1, getLang("9700330"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn2, getLang("9700331"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tabBtn3, getLang("9700332"))
    self:updateFlagGroup()

    -- 页签3 任务奖励 列表头
    self.ui.m_tab3Title:setString(getLang("9700348"))
    self.ui.m_nameLabel:setString(getLang("9700349"))
    self.ui.m_relationshipLabel:setString(getLang("9700350"))
    self.ui.m_levelLabel:setString(getLang("9700351"))
    self.ui.m_serverLabel:setString(getLang("9700352"))
    self.ui.m_rewardLabel:setString(getLang("9700358"))

    -- 页签3 没有好友时邀请按钮文本
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_invitBtn, getLang("9700357"))
    return true
end

function CallFriendsPopupView:updateView()
    if self.m_viewType == 1 then
        self.ui.m_tab1View:setVisible(true)
        self.ui.m_tab2View:setVisible(false)
        self.ui.m_tab3View:setVisible(false)
        -- dump(callFriendsCtrl.invitationTaskTbl, "callFriendsCtrl.invitationTaskTbl is ~~~~~~~~~~~~~~~~")
        for _,info in pairs(callFriendsCtrl.invitationTaskTbl) do
            info["updateDotCallback"] = function() self:updateRedPoint1() end
        end
        self.ui:setTableViewDataSource("m_invitationTaskList", callFriendsCtrl.invitationTaskTbl)
    elseif self.m_viewType == 2 then
        self.ui.m_tab1View:setVisible(false)
        self.ui.m_tab2View:setVisible(true)
        self.ui.m_tab3View:setVisible(false)
        if self.pointRewardView == nil then
            local viewSize = self.ui.m_tab2View:getContentSize()
            local view = Drequire("game.activity.CallFriends.CallFriendsPointReward").create(viewSize, callFriendsCtrl)
            self.ui.m_tab2View:addChild(view)
            self.pointRewardView = view
        end
    elseif self.m_viewType == 3 then
        self.ui.m_tab1View:setVisible(false)
        self.ui.m_tab2View:setVisible(false)
        self.ui.m_tab3View:setVisible(true)
        if callFriendsCtrl.dailyMissionFriendData then
            self.ui.m_invitBtn:setVisible(false)
            for _,info in pairs(callFriendsCtrl.dailyMissionFriendData) do
                info["updateDotCallback"] = function() self:updateRedPoint3() end
            end
            self.ui:setTableViewDataSource("m_missionRewardList", callFriendsCtrl.dailyMissionFriendData)
        else
            self.ui.m_invitBtn:setVisible(true)
        end
    end
end

-- 初始化所有Flag上的邀请信息
function CallFriendsPopupView:initFlagInfo()
    self.ui.m_description1:setString(getLang("9700333"))
    self.ui.m_description2:setString(getLang("9700334"))
    self.ui.m_description3:setString(getLang("9700333"))
    self.ui.m_description4:setString(getLang("9700334"))
    self.ui.m_description5:setString(getLang("9700345"))
    self.ui.m_friendsNum1:setString(tostring(callFriendsCtrl.mainUiData.inviteNum))
    self.ui.m_friendsNum3:setString(tostring(callFriendsCtrl.mainUiData.inviteNum))
    self.ui.m_friendsNum2:setString(tostring(callFriendsCtrl.mainUiData.subInviteNum))
    self.ui.m_friendsNum4:setString(tostring(callFriendsCtrl.mainUiData.subInviteNum))
    self.ui.m_maxLabel1:setString(getLang("9700335"))
    self.ui.m_maxLabel2:setString(getLang("9700335"))
    self.ui.m_maxLabel3:setString(getLang("9700335"))
    self.ui.m_maxLabel4:setString(getLang("9700335"))
    if callFriendsCtrl.mainUiData.inviteNum >= callFriendsCtrl.mainUiData.inviteNumMax then
        self.ui.m_maxLabel1:setVisible(true)
        self.ui.m_maxLabel3:setVisible(true)
    else
        self.ui.m_maxLabel1:setVisible(false)
        self.ui.m_maxLabel3:setVisible(false)
    end
    if callFriendsCtrl.mainUiData.subInviteNum >= callFriendsCtrl.mainUiData.subInviteNumMax then
        self.ui.m_maxLabel2:setVisible(true)
        self.ui.m_maxLabel4:setVisible(true)
    else
        self.ui.m_maxLabel2:setVisible(false)
        self.ui.m_maxLabel4:setVisible(false)
    end
end

-- 更新需要显示的Flag组
function CallFriendsPopupView:updateFlagGroup()
    if self.m_viewType==1 or self.m_viewType==3 then
        self.ui.m_flagGroup1:setVisible(true)
        self.ui.m_flagGroup2:setVisible(false)
    elseif self.m_viewType==2 then
        self.ui.m_flagGroup1:setVisible(false)
        self.ui.m_flagGroup2:setVisible(true)
        if callFriendsCtrl.scoreData then
            self.ui.m_scoreNum:setString(tostring(callFriendsCtrl.scoreData.sumRebate))
        end
    end
end

--更新红点提示计数
function CallFriendsPopupView:updateRedPoint1()
    if callFriendsCtrl.dotCount1 <= 0 then
        self.ui.m_redDotNode1:setVisible(false)
    else
        self.ui.m_redDotNode1:setVisible(true)
        self.ui.m_redDotLabel1:setString(tostring(callFriendsCtrl.dotCount1))
    end
end

function CallFriendsPopupView:updateRedPoint2()
    if callFriendsCtrl.dotCount2 <= 0 then
        self.ui.m_redDotNode2:setVisible(false)
    else
        self.ui.m_redDotNode2:setVisible(true)
        self.ui.m_redDotLabel2:setString(tostring(callFriendsCtrl.dotCount2))
    end
end

function CallFriendsPopupView:updateRedPoint3()
    if callFriendsCtrl.dotCount3 <= 0 then
        self.ui.m_redDotNode3:setVisible(false)
    else
        self.ui.m_redDotNode3:setVisible(true)
        self.ui.m_redDotLabel3:setString(tostring(callFriendsCtrl.dotCount3))
    end
end

function CallFriendsPopupView:onEnter()
    -- “呼朋唤友”
    self:setTitleName(getLang("9700313"))

    -- 设置Flag上的文本
    self.ui.m_description1:setString(getLang("9700333"))
    self.ui.m_description2:setString(getLang("9700334"))
    self.ui.m_description3:setString(getLang("9700333"))
    self.ui.m_description4:setString(getLang("9700334"))
    self.ui.m_description5:setString(getLang("9700345"))

    local function callback1()
        self:initFlagInfo()
        self:updateView()
        self:updateFlagGroup()
        self:updateRedPoint1()
        self:updateRedPoint2()
        self:updateRedPoint3()
    end

    local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_CallFriendsPopupUIData_ProcessDone")
    registerScriptObserver(self, self.updateView, "MSG_DailyMissionUi_DataProcessDone")
    registerScriptObserver(self, self.updateFlagGroup, "callnewuser_reward_process_box")
    registerScriptObserver(self, self.updateRedPoint, "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
end

function CallFriendsPopupView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_CallFriendsPopupUIData_ProcessDone")
    unregisterScriptObserver(self, "MSG_DailyMissionUi_DataProcessDone")
    unregisterScriptObserver(self, "callnewuser_reward_process_box")
    unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_RED_DOT")
end

function CallFriendsPopupView:onTabBtn1Click()
    self.ui.m_tabBtn1:setEnabled(false)
    self.ui.m_tabBtn2:setEnabled(true)
    self.ui.m_tabBtn3:setEnabled(true)
    self.m_viewType = 1
    self:updateView()
    self:updateFlagGroup()
end

function CallFriendsPopupView:onTabBtn2Click()
    self.ui.m_tabBtn1:setEnabled(true)
    self.ui.m_tabBtn2:setEnabled(false)
    self.ui.m_tabBtn3:setEnabled(true)
    self.m_viewType = 2
    self:updateView()
    self:updateFlagGroup()
end

function CallFriendsPopupView:onTabBtn3Click()
    if not self.isreqDailyMissionView then
        callFriendsCtrl:reqDailyMissionFriendData()
        self.isreqDailyMissionView = true
    end
    self.ui.m_tabBtn1:setEnabled(true)
    self.ui.m_tabBtn2:setEnabled(true)
    self.ui.m_tabBtn3:setEnabled(false)
    self.m_viewType = 3
    self:updateView()
    self:updateFlagGroup()
end

function CallFriendsPopupView:updateRedPoint(ref)
    local tbl = dictToLuaTable(ref)
    if tbl.activityId == self.activityId then
        self:updateRedPoint2()
        self:updateRedPoint3()
    end
end

function CallFriendsPopupView:onClickInvitBtn()
    local shareId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "para1")
    local shareCtr = require("game.FestivalActivities.FestivalActivitiesShareController").getInstance()
    shareCtr:setActityAndShardId(self.activityId,shareId)
    shareCtr:showShareView()
end


return CallFriendsPopupView