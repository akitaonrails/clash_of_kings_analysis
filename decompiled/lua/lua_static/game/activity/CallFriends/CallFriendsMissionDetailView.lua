local CallFriendsMissionDetailView = class("CallFriendsMissionDetailView", function()
    return PopupBaseView:create()
end)

local callFriendsCtrl = require("game.activity.CallFriends.CallFriendsController").getInstance()

function CallFriendsMissionDetailView:ctor(friendUid)
    self.friendUid = friendUid
    self.rewardId = nil
    self.missionData = nil
end

function CallFriendsMissionDetailView:create(friendUid)
    local view = CallFriendsMissionDetailView.new(friendUid)
    Drequire("game.activity.CallFriends.CallFriendsMissionDetailView_ui"):create(view, 0)
    if view:initView() then return view end
end

function CallFriendsMissionDetailView:initView()
    callFriendsCtrl:reqFriendMissionDetail(self.friendUid)
    self.ui.m_titleTTF:setString(getLang("9700360"))
    -- 领奖说明
    self.ui.m_rwdInfoTTF:setString(getLang("9700364"))
    registerTouchHandler(self)
    return true
end

function CallFriendsMissionDetailView:updateView()
    if self.missionData then
        for _,data in pairs(self.missionData) do
            data["friendUid"] = self.friendUid
        end
        self.ui:setTableViewDataSource("m_listTableView", self.missionData)
    end
    if self.rewardId and self.rewardId~="" then
        self:setReward(self.rewardId, true)
    end
end

-- "MissionDetail is ~~~~~~~~~~~~~~~~~~~" = {
--     "_cok_"      = "258460000064"
--     "addingTime" = "1551258481"
--     "infoDic" = {
--         "activityId" = "57354"
--         "friendUid"  = "153008750000492"
--     }
--     "rewardId"   = "253521"
--     "taskArray" = {
--         1 = {
--             "taskDialog"     = "9700301"
--             "taskId"         = "32230100"
--             "taskProcessNum" = "1"
--             "taskTargetNum"  = "1"
--         }
--         2 = {
--             "taskDialog"     = "9700302"
--             "taskId"         = "32230101"
--             "taskProcessNum" = "0"
--             "taskTargetNum"  = "3"
--         }
--         3 = {
--             "taskDialog"     = "9700303"
--             "taskId"         = "32230102"
--             "taskProcessNum" = "0"
--             "taskTargetNum"  = "1"
--         }
--         4 = {
--             "taskDialog"     = "9700304"
--             "taskId"         = "32230103"
--             "taskProcessNum" = "0"
--             "taskTargetNum"  = "1"
--         }
--         5 = {
--             "taskDialog"     = "9700305"
--             "taskId"         = "32230104"
--             "taskProcessNum" = "0"
--             "taskTargetNum"  = "1"
--         }
--         6 = {
--             "taskDialog"     = "9700306"
--             "taskId"         = "32230105"
--             "taskProcessNum" = "0"
--             "taskTargetNum"  = "5"
--         }
--         7 = {
--             "taskDialog"     = "9700307"
--             "taskId"         = "32230106"
--             "taskProcessNum" = "0"
--             "taskTargetNum"  = "1"
--         }
--         8 = {
--             "taskDialog"     = "9700308"
--             "taskId"         = "32230107"
--             "taskProcessNum" = "0"
--             "taskTargetNum"  = "1"
--         }
--         9 = {
--             "taskDialog"     = "9700309"
--             "taskId"         = "32230108"
--             "taskProcessNum" = "0"
--             "taskTargetNum"  = "5"
--         }
--         10 = {
--             "taskDialog"     = "9700310"
--             "taskId"         = "32230109"
--             "taskProcessNum" = "0"
--             "taskTargetNum"  = "1"
--         }
--     }
-- }
function CallFriendsMissionDetailView:parseMissionData(dict)
    if not self.missionData then
        local tbl = dictToLuaTable(dict)
        -- dump(tbl, "MissionDetail is ~~~~~~~~~~~~~~~~~~~")
        self.rewardId = tbl.rewardId
        self.missionData = tbl.taskArray
    end
    self:updateView()
end

function CallFriendsMissionDetailView:setReward(rewardId, beRequest)
    local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        for _,rewardInfo in pairs(rewardData) do
            rewardInfo["scale"] = 0.72
            rewardInfo["iconWidth"] = 100
            rewardInfo["posy"] = 89
        end
		self.ui:setTableViewDataSource("m_rewardList", rewardData)
	elseif beRequest then
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

function CallFriendsMissionDetailView:onEnter()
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
    registerScriptObserver(self, self.parseMissionData, "MSG_CF_MissionDetail_Back")
end

function CallFriendsMissionDetailView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "MSG_CF_MissionDetail_Back")
end

function CallFriendsMissionDetailView:cellSizeForTable(view, idx)
    if view == self.ui.m_rewardList then
        return 100, 100
    end
    if view == self.ui.m_listTableView then
        return 540, 69
    end
end

function CallFriendsMissionDetailView:onCloseButtonClick()
	-- if self.m_state == STATE_IDLE then
    -- end
    PopupViewController:call("removePopupView", self)
end

function CallFriendsMissionDetailView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        return true
    end

    return false
end

function CallFriendsMissionDetailView:onTouchMoved(x, y)

end

function CallFriendsMissionDetailView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        PopupViewController:call("removePopupView", self)
    end
end

return CallFriendsMissionDetailView