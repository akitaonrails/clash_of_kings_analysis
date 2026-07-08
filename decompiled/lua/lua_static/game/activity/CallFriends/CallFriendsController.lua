local CallFriendsController = class("CallFriendsController")
local _callfriends_controller_instance_  = nil

-- 邀请好友奖励
------------------------------邀请UI callnewuser.invite_task_ui Starts--------------------
local InvitationTaskUICmd = class("InvitationTaskUICmd", LuaCommandBase)
function InvitationTaskUICmd.create(activityId, callBack)
    local ret = InvitationTaskUICmd.new()
    ret._callBack = callBack
    ret:initWithName("callnewuser.invite_task_ui")
    ret:putParam("activityId", CCString:create(activityId))
    return ret
end

function InvitationTaskUICmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    -- dump(tbl, "InvitationTaskUICmd:handleReceive is ~~~~~~~~~~~~~~")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end
--------------------------------callnewuser.invite_task_ui Ends----------------------------

function CallFriendsController:reqUIData()
	local function callBackFunc( tbl )
        self:processUIData(tbl)
	end
	local cmd = InvitationTaskUICmd.create(self.activityId, callBackFunc)
	cmd:send()
end

-- "InvitationTaskUICmd:handleReceive is ~~~~~~~~~~~~~~" = {
--     "_cok_"           = "805572000109"
--     "addingTime"      = "1550806374"
--     "infoDic" = {
--         "activityId" = "57354"
--     }
--     "inviteNum"       = "1"
--     "inviteNumMax"    = "3"
--     "subInviteNum"    = "1"
--     "subInviteNumMax" = "9"
--     "taskArray" = {
--         1 = {
--             "dialogId"    = "9700336"
--             "dialogParam" = "0"
--             "rewardCount" = "0"
--             "rewardId"    = "253522"
--             "taskId"      = "32230001"
--             "taskType"    = "1"
--         }
--         2 = {
--             "dialogId"    = "9700337"
--             "dialogParam" = "1"
--             "rewardCount" = "1"
--             "rewardId"    = "253523"
--             "taskId"      = "32230002"
--             "taskType"    = "3"
--         }
--         3 = {
--             "dialogId"    = "9700337"
--             "dialogParam" = "2"
--             "rewardCount" = "1"
--             "rewardId"    = "253524"
--             "taskId"      = "32230003"
--             "taskType"    = "3"
--         }
--         4 = {
--             "dialogId"    = "9700337"
--             "dialogParam" = "3"
--             "rewardCount" = "1"
--             "rewardId"    = "253525"
--             "taskId"      = "32230004"
--             "taskType"    = "3"
--         }
--         5 = {
--             "dialogId"    = "9700340"
--             "dialogParam" = "10"
--             "rewardCount" = "0"
--             "rewardId"    = "253526"
--             "taskId"      = "32230005"
--             "taskType"    = "2"
--         }
--         6 = {
--             "dialogId"    = "9700340"
--             "dialogParam" = "15"
--             "rewardCount" = "0"
--             "rewardId"    = "253527"
--             "taskId"      = "32230006"
--             "taskType"    = "2"
--         }
--         7 = {
--             "dialogId"    = "9700340"
--             "dialogParam" = "20"
--             "rewardCount" = "0"
--             "rewardId"    = "253528"
--             "taskId"      = "32230007"
--             "taskType"    = "2"
--         }
--     }
-- }

function CallFriendsController:processUIData(tbl)
    self.mainUiData = {
        ["inviteNum"] = tbl.inviteNum,
        ["inviteNumMax"] = tbl.inviteNumMax,
        ["subInviteNum"] = tbl.subInviteNum,
        ["subInviteNumMax"] = tbl.subInviteNumMax,
    }
    self.invitationTaskTbl = {}
    for index, task in pairs(tbl.taskArray) do
        local titleNums = string.split(task.dialogParam, ";")
        local taskTitle = getLangWithTable(tostring(task.dialogId), titleNums)
        self.invitationTaskTbl[index] = {
            ["taskType"] = task.taskType,
            ["taskId"] = task.taskId,
            ["taskTitle"] = taskTitle,
            ["isHaveInvited"] = tonumber(self.mainUiData.inviteNum)>0 and true or false,
            ["rewardCount"] = task.rewardCount,
            ["rewardId"] = task.rewardId,
            ["rewardCountMax"] = task.rewardCountMax~=nil and task.rewardCountMax or "0",
        }
        self.dotCount1 = self.dotCount1 + tonumber(task.rewardCount)
    end
    CCSafeNotificationCenter:postNotification("MSG_CallFriendsPopupUIData_ProcessDone") 
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.activityId), "activityId")
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict) 
     
end

--------------------------------邀请奖励领取 callnewuser.invite_task_finish Starts--------------------------------
local TaskFinishCmd = class("TaskFinishCmd", LuaCommandBase)
function TaskFinishCmd.create(activityId, taskId, callBack)
    local ret = TaskFinishCmd.new()
    ret._callBack = callBack
    ret:initWithName("callnewuser.invite_task_finish")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("taskId",CCString:create(taskId))
    return ret
end

function TaskFinishCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    -- dump(tbl, "TaskFinishCmd:handleReceive+++")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(params)
    end
    return true
end
------------------------------------------------callnewuser.invite_task_finish Ends--------------------------

function CallFriendsController:reqInvitationTaskReward(taskId)
	local function callBackFunc( params )
        CCSafeNotificationCenter:postNotification("MSG_Invitation_Task_Reward_Back", params)
	end
	local cmd = TaskFinishCmd.create(self.activityId, taskId, callBackFunc)
    cmd:send()
end

-------------------------------------------- callnewuser.rebate_score_ui Start --------------------------------------------
-- 积分奖励数据
local GetRebateScoreUiCmd = class("GetRebateScoreUiCmd", LuaCommandBase)
function GetRebateScoreUiCmd.create(activityId, callBack)
    local ret = GetRebateScoreUiCmd.new()
    ret:initWithName("callnewuser.rebate_score_ui")
    ret._callback = callBack
    ret:putParam("activityId", CCString:create(activityId))
    return ret
end

function GetRebateScoreUiCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callback then
        self._callback(tbl)
    end
    return true
end

-- 请求积分和奖励数据，通过通知来告知
function CallFriendsController:reqRebateScoreUiData()
    if self.scoreData == nil then
        local function callBackFunc( tbl )
    -- " GetRebateScoreUiCmd.handleReceive() tbl is:" = {
    --     "_cok_"               = "800600000124"
    --     "addingTime"          = "1550806855"
    --     "exchangeId2CountMap" = ""
    --     "friendArray" = {
    --         1 = {
    --             "bindTime"        = "1550731516578"
    --             "depth"           = "1"
    --             "friendName"      = "显位"
    --             "friendServerId"  = "322"
    --             "friendUid"       = "153008750000492"
    --             "mbLevel"         = "0"
    --             "proportion"      = "10"
    --             "showRebateScore" = "0"
    --         }
    --     }
    --     "infoDic" = {
    --         "activityId" = "57354"
    --     }
    --     "rewardBox"           = ""
    --     "sumRebate"           = "0"
    --     "sumRebateScore"      = "0"
    --     "targetId2Reward"     = "1;253529|2;253530|3;253531|4;253532|5;253533|6;253534"
    --     "targetId2Score"      = "1;20|2;100|3;200|4;400|5;1000|6;2000"
    -- }
            tbl.dollarId = tonumber(tbl.dollar) or 215116
            self.scoreData = tbl
            CCSafeNotificationCenter:call("postNotification", "callnewuser_rebate_score_ui")
            self:updateRewardTips()
        end
        local cmd = GetRebateScoreUiCmd.create(self.activityId, callBackFunc)
        cmd:send()
    else
        CCSafeNotificationCenter:call("postNotification", "callnewuser_rebate_score_ui")
    end
end

function CallFriendsController:getScoreDataInfo()
    return self.scoreData
end

function CallFriendsController:updateRewardTips()
    if self.scoreData == nil then
        return
    end
    local curScore = tonumber(self.scoreData.sumRebateScore) or 0

    local function getList(str, beNum)
        local tmp = string.split(str, "|")
        local tmpTbl = {}
        for _, value in pairs(tmp) do
            local list = string.split(value, ";")
            tmpTbl[#tmpTbl + 1] = beNum and tonumber(list[2]) or list[2]
        end
        table.sort(tmpTbl)
        return tmpTbl
    end

    local scoreList = getList(self.scoreData.targetId2Score, true)
    local rewardBox = string.split(self.scoreData.rewardBox, ";")
    local rewardTbl = {}
    for _, key in pairs(rewardBox) do
        if tonumber(key) then
            rewardTbl[tonumber(key)] = true
        end
    end
    local canRewardNum = 0
    for i = 1, #scoreList do
        if not rewardTbl[i] 
            and curScore >= scoreList[i]
            then
            canRewardNum = canRewardNum + 1
        end
    end
    self.dotCount2 = canRewardNum
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.activityId), "activityId")
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict) 
end
-------------------------------------------- callnewuser.rebate_score_ui End --------------------------------------------

-------------------------------------------- callnewuser.reward_process_box Start --------------------------------------------
-- 积分领取美元
local getRebateScoreRewardCmd = class("getRebateScoreRewardCmd", LuaCommandBase)
function getRebateScoreRewardCmd.create(activityId, targetId, callBack)
    local ret = getRebateScoreRewardCmd.new()
    ret:initWithName("callnewuser.reward_process_box")
    ret._callback = callBack
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("targetId", CCString:create(targetId))
    return ret
end

function getRebateScoreRewardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callback then
        self._callback(tbl)
    end
    return true
end

function CallFriendsController:getRebateScoreReward(targetId)
    local function callBackFunc( tbl )
        if self.scoreData.rewardBox == "" then
            self.scoreData.rewardBox = tostring(tbl.infoDic.targetId)
        else
            self.scoreData.rewardBox = self.scoreData.rewardBox..";"..tbl.infoDic.targetId
        end
        -- 此处有点疑问
        self.scoreData.sumRebate = tbl.sumRebate
        createTableFlyReward(tbl.rewardArray)
        local dollarNum = tonumber(tbl.dollarNum)
        if self.dollarId and dollarNum then
            local tinfo = ToolController:call("getToolInfoForLua", self.dollarId) --“美元”
            if tinfo then
                tinfo:call("setCNT", dollarNum)
            end
        end
        -- 需刷新奖励信息
        CCSafeNotificationCenter:call("postNotification", "callnewuser_reward_process_box")
        self:updateRewardTips()
    end
    local cmd = getRebateScoreRewardCmd.create(self.activityId, targetId, callBackFunc)
    cmd:send()
end

-------------------------------------------- callnewuser.reward_process_box End ----------------------------------------------


-------------------------------------------- callnewuser.exchange_reward Start --------------------------------------------
local CallFriendsBuyRewardCmd = class("CallFriendsBuyRewardCmd",LuaCommandBase)
function CallFriendsBuyRewardCmd:ctor(activityId, id, callBack)
    self.super.ctor(self, "callnewuser.exchange_reward")
    self:putParam("activityId",CCString:create(activityId))
    self:putParam("targetExchangeId",CCString:create(id))
    self._callback = callBack
end
function CallFriendsBuyRewardCmd:handleReceive( dict )
    local tbl, params = self:parseMsg(dict,true)
    if type(tbl) == "boolean" then
        return tbl
    end

    self._callback(tbl, params)
    return true
end

function CallFriendsController:buyReward(id)
    local function callBackFunc( tbl, params)
        local IdMap = self.scoreData.exchangeId2CountMap
        if IdMap == "" then
            IdMap = id ..";1"
        else
            IdMap = IdMap.."|"..id ..";1"
        end
        self.scoreData.exchangeId2CountMap = IdMap
            -- 需刷新奖励信息
        CCSafeNotificationCenter:call("postNotification", "VirtualExchangeLiBaoShowView:showLibaoResultView", params)
    end
    local cmd = CallFriendsBuyRewardCmd.new(self.activityId, id, callBackFunc)
    cmd:send()
end  
-------------------------------------------- callnewuser.exchange_reward End --------------------------------------------

-------------------------------------------- callnewuser.bind_task_ui Start --------------------------------------------
local DailyMissionUiCmd = class("DailyMissionUiCmd", LuaCommandBase)
function DailyMissionUiCmd.create(activityId, callBack)
    local ret = DailyMissionUiCmd.new()
    ret._callBack = callBack
    ret:initWithName("callnewuser.bind_task_ui")
    ret:putParam("activityId", CCString:create(activityId))
    return ret
end

function DailyMissionUiCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

function CallFriendsController:reqDailyMissionFriendData()
    if self.dailyMissionFriendData==nil and self.dailyMissionRewardId==nil then
        local function callBackFunc( tbl )
            self.dailyMissionFriendData = tbl.friendArray
            self.dailyMissionRewardId = tbl.boxRewardId
            self.dotCount3 = 0
            for _,info in pairs(tbl.friendArray or {}) do
                if info.boxState == "2" then
                    self.dotCount3 = self.dotCount3 + 1
                end
            end
            CCSafeNotificationCenter:postNotification("MSG_DailyMissionUi_DataProcessDone")
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(self.activityId), "activityId")
            CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict) 
        end
        local cmd = DailyMissionUiCmd.create(self.activityId, callBackFunc)
        cmd:send()
    else
        CCSafeNotificationCenter:postNotification("MSG_DailyMissionUi_DataProcessDone")
    end
end
-------------------------------------------- callnewuser.bind_task_ui End ----------------------------------------------

-------------------------------------------- callnewuser.bind_task_box_reward Start ----------------------------------------------
local GetMissionRewardCmd = class("GetMissionRewardCmd", LuaCommandBase)
function GetMissionRewardCmd.create(activityId, childUid, callBack)
    local ret = GetMissionRewardCmd.new()
    ret._callBack = callBack
    ret:initWithName("callnewuser.bind_task_box_reward")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("childUid", CCString:create(childUid))
    return ret
end

function GetMissionRewardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    -- dump(tbl, "GetMissionRewardCmd:handleReceive is ~~~~~~~~~~~~~~")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(params)
    end
    return true
end

function CallFriendsController:reqDailyMissionReward(childUid)
	local function callBackFunc( params )
        CCSafeNotificationCenter:postNotification("MSG_CF_DailyMission_RewardBack", params)
	end
	local cmd = GetMissionRewardCmd.create(self.activityId, childUid, callBackFunc)
    cmd:send()
end
-------------------------------------------- callnewuser.bind_task_box_reward End ------------------------------------------------

-------------------------------------------- callnewuser.bind_task_detail Start --------------------------------------------------
local FriendMissionDetailCmd = class("FriendMissionDetailCmd", LuaCommandBase)
function FriendMissionDetailCmd.create(activityId, friendUid, callBack)
    local ret = FriendMissionDetailCmd.new()
    ret._callBack = callBack
    ret:initWithName("callnewuser.bind_task_detail")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("friendUid", CCString:create(friendUid))
    return ret
end

function FriendMissionDetailCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    -- dump(tbl, "FriendMissionDetailCmd:handleReceive is ~~~~~~~~~~~~~~")
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(params)
    end
    return true
end

function CallFriendsController:reqFriendMissionDetail(friendUid)
	local function callBackFunc( params )
        CCSafeNotificationCenter:postNotification("MSG_CF_MissionDetail_Back", params)
	end
	local cmd = FriendMissionDetailCmd.create(self.activityId, friendUid, callBackFunc)
    cmd:send()
end
-------------------------------------------- callnewuser.bind_task_detail End ----------------------------------------------------


function CallFriendsController.getInstance()    
    if not _callfriends_controller_instance_ then 
        _callfriends_controller_instance_ = CallFriendsController.new()
    end
    return _callfriends_controller_instance_
end

-- 数据初始化
function CallFriendsController:initData(activityId)
    -- dump(activityId, " CallFriendsController:initData activityId is: ")
    self.activityId = activityId   
    self.mainUiData = nil 
    self.scoreData = nil
    self.dailyMissionFriendData = nil
    self.dailyMissionRewardId = nil
    --红点提示计数
    self.dotCount1 = 0
    self.dotCount2 = 0
    self.dotCount3 = 0
end

return CallFriendsController
