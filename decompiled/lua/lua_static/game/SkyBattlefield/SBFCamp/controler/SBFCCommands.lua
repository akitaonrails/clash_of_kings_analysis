local SBFCCommands = class("SBFCCommands")
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

---------------------------------协议---------------------------
----主界面----
local CampStageInfoCmd = class("CampStageInfoCmd", LuaCommandBase)
function CampStageInfoCmd:sendServer(data)
    local cmd = CampStageInfoCmd.new()
    cmd:initWithName("skyGameHandler.info")
    cmd:send()
end

function CampStageInfoCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    -- 关闭期skyGameHandler.info
    if tbl.curMainFSM == "-1"  then
        LuaController:flyHint("","",getLang("52661160"))
        return
    end
    if  tbl.subFSM == "-2" then
        LuaController:flyHint("","",getLang("52661161"))
        return
    end
    SBFCampCtrl.getInstance():initCamp(tbl)
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFSkyMainView"):create()
	PopupViewController:addPopupInView(view)
    --CCSafeNotificationCenter:postNotification("ON_CAMP_STAGE_INFO_BACK")
    return true
end
-- 天使阵营界面 协议
local AngelCampCmd = class("AngelCampCmd", LuaCommandBase)
function AngelCampCmd:sendServer(type)
    self.angle_type = type
    local cmd = AngelCampCmd.new()
    cmd:initWithName("skyGameHandler.angel_camp")
    if type ~= "" then
        cmd:putParam("angelType", CCString:create(type))
    end
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function AngelCampCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    if not SBFCampCtrl.getInstance():checkSignUp(tbl) then
        LuaController:flyHint("", "", getLang("52661038"))
        return
    end
    --dump(tbl, "AngelCampCmd handleReceive")
    SBFCampCtrl.getInstance():initCamp(tbl)

    if self.angle_type == "" then
        
        local SBFCController = require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance()

        if SBFCController:isRRPeriod_SingUp() then
           self.m_campSelectView = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFSignCampSelectView"):create()
            PopupViewController:addPopupInView(self.m_campSelectView)
        else
            self.m_campSelectView = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampSelectView"):create()
            PopupViewController:addPopupInView(self.m_campSelectView)
        end
    else
        CCSafeNotificationCenter:postNotification("REFRESH_CAMP")
    end
    return true
end
-- 天使阵营界面 报名排行 协议
local AngelCampSignUpRank = class("AngelCampSignUpRank", LuaCommandBase)
function AngelCampSignUpRank:sendServer(id)
    local cmd = AngelCampSignUpRank.new()
    if type == 1 then
        cmd:initWithName("skyFightHandler.angel_camp_info")
    else
        cmd:initWithName("skyGameHandler.angel_camp_info")
    end
    cmd:putParam("campId", CCInteger:create(id))
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function AngelCampSignUpRank:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "AngelCampSignUpRank handleReceive")
    SBFCampCtrl.getInstance():initSignRankData(tbl)
    -- CCSafeNotificationCenter:postNotification("ANGEL_CAMP_INFO_BACK")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampSignInRank"):create()
    PopupViewController:addPopupInView(view)
    return true
end
-- 报名 协议
local SignImCmd = class("SignImCmd", LuaCommandBase)
function SignImCmd:sendServer(id)
    local cmd = SignImCmd.new()
    cmd:initWithName("skyGameHandler.signUp")
    cmd:putParam("campId", CCInteger:create(id))
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function SignImCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    --dump(tbl, "SignImCmd handleReceive")
    SBFCampCtrl.getInstance():initCamp(tbl)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    playerInfo:setProperty("battlefieldCampId",2)	 

     local SBFCController = require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance()

        if SBFCController:isRRPeriod_SingUp() then
             CCSafeNotificationCenter:postNotification("skyGameHandler.signUp",CCString:create(tbl.signCid))
        else 
            CCSafeNotificationCenter:postNotification("skyGameHandler.signUp",CCString:create(tbl.cId))
        end 
   
    return true
end
-- 取消报名 协议
local cancelSignImCmd = class("cancelSignImCmd", LuaCommandBase)
function cancelSignImCmd:sendServer(id)
    local cmd = cancelSignImCmd.new()
    cmd:initWithName("skyGameHandler.cancelSignUp")
    cmd:putParam("campId", CCInteger:create(id))
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function cancelSignImCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    --dump(tbl, "SignImCmd handleReceive")
    SBFCampCtrl.getInstance():refreshSginCampId(-1)
    CCSafeNotificationCenter:postNotification("skyGameHandler.signUp")
    return true
end
-- 领袖选举 协议
local LeaderElectionCmd = class("LeaderElectionCmd", LuaCommandBase)
function LeaderElectionCmd:sendServer()
    local cmd = LeaderElectionCmd.new()
    cmd:initWithName("skyGameHandler.electView")
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function LeaderElectionCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "LeaderElectionCmd handleReceive")
    SBFCampCtrl.getInstance():initCamp(tbl)
    if self.m_leaderElectionView == nil then
        self.m_leaderElectionView = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFLeaderElectionView"):create()
        PopupViewController:addPopupInView(self.m_leaderElectionView)
    else
        CCSafeNotificationCenter:postNotification("REFRESH_ElectionView")
    end
   
    return true
end
-- 投票 协议
local VoteCmd = class("VoteCmd", LuaCommandBase)
function VoteCmd:sendServer(id)
    local cmd = VoteCmd.new()
    cmd:initWithName("skyGameHandler.electVote")
    cmd:putParam("uid", CCString:create(id))
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function VoteCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "VoteCmd handleReceive")
    SBFCampCtrl.getInstance():initCamp(tbl)
    SBFCampCtrl.getInstance():onVoteSuccess(tbl)
    CCSafeNotificationCenter:postNotification("LEADER_VOTE_CALLBACK")
   -- LeaderElectionCmd:sendServer()
    return true
end
-- 领袖选举查询 协议
local electViewSearch = class("electViewSearch", LuaCommandBase)
function electViewSearch:sendServer(name)
    local cmd = electViewSearch.new()
    if SkyBattlefieldController:isSkyBattlefield() then
        cmd:initWithName("skyFightHandler.electViewSearch")
    else
        cmd:initWithName("skyGameHandler.electViewSearch")
    end
   
    cmd:putParam("name", CCString:create(name))
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function electViewSearch:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "VoteCmd handleReceive")
    SBFCampCtrl.getInstance():initCamp(tbl)
    CCSafeNotificationCenter:postNotification("LEADER_SEARCH_CALLBACK")
    return true
end
-- 任务 协议
local TaskCmd = class("TaskCmd", LuaCommandBase)
function TaskCmd:sendServer()
    local cmd = TaskCmd.new()
    cmd:initWithName("skyGameHandler.electTaskList")
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function TaskCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "TaskCmd handleReceive")
    SBFCampCtrl.getInstance():initCamp(tbl)
    CCSafeNotificationCenter:postNotification("UPDATE_TASK_RED")
    return true
end
-- 官员任命面板 协议
local AppointOfficerDataCmd = class("AppointOfficerDataCmd", LuaCommandBase)
function AppointOfficerDataCmd:sendServer(cancel,id)
    local cmd = AppointOfficerDataCmd.new()
    cmd:initWithName("skyFightHandler.appointOfficerData")
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function AppointOfficerDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    SBFCampCtrl.getInstance():initCamp(tbl)
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFOfficialAppointmentView"):create()
    PopupViewController:addPopupInView(view)
    --CCSafeNotificationCenter:postNotification("LEADER_SEARCH_CALLBACK")
    return true
end
-- 官员任命 协议
local AppointOfficerCmd = class("AppointOfficerCmd", LuaCommandBase)
function AppointOfficerCmd:sendServer(cancel,id)
    local cmd = AppointOfficerCmd.new()
    cmd:initWithName("skyFightHandler.appointOfficer")
    cmd:putParam("cancel", CCBool:create(cancel))
    cmd:putParam("toUid", CCString:create(id))
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function AppointOfficerCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    SBFCampCtrl.getInstance():appointOfficerSuccess(tbl)
    CCSafeNotificationCenter:postNotification("skyFightHandler.appointOfficer",params)
    return true
end
-- 科技 协议
local ScienceCmd = class("ScienceCmd", LuaCommandBase)
function ScienceCmd:sendServer(type)
    self.type = type
    local cmd = ScienceCmd.new()
    cmd:initWithName("skyFightHandler.upScienceData")
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function ScienceCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    SBFCampCtrl.getInstance():initCamp(tbl)
    if  self.type == 0 then
        local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFScienceUpLevelView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCSafeNotificationCenter:postNotification("SCIENCE_REFRESH")
    end
    return true
end
-- 科技升级 协议
local ScienceUpLevelCmd = class("ScienceUpLevelCmd", LuaCommandBase)
function ScienceUpLevelCmd:sendServer(id)
    local cmd = ScienceUpLevelCmd.new()
    cmd:initWithName("skyFightHandler.upScience")
    cmd:putParam("configId", CCString:create(id))
    cmd:putParam("test", CCBool:create(false))
    cmd:send()
end
function ScienceUpLevelCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    -- 升级成功重新请求数据 刷新
    ScienceCmd:sendServer(1)
    --SBFCampCtrl.getInstance():initCamp(tbl)
    --CCSafeNotificationCenter:postNotification("LEADER_SEARCH_CALLBACK")
    return true
end
-- 阵营详情 协议
local SBFCampDetailCmd = class("skyFightHandler.campDetail", LuaCommandBase)
function SBFCampDetailCmd:sendServer(type)
    local cmd = SBFCampDetailCmd.new()
    if SkyBattlefieldController:isSkyBattlefield() then
        cmd:initWithName("skyFightHandler.campDetail")
    else
        cmd:initWithName("skyGameHandler.campDetail")
    end
    cmd:send()
end
function SBFCampDetailCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
  
    SBFCampCtrl.getInstance():initCampDetail(tbl)
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampView"):create()
    PopupViewController:addPopupInView(view)
    return true
end
-- 阵营改名 协议
local CampChangeNameCmd = class("CampChangeNameCmd", LuaCommandBase)
function CampChangeNameCmd:sendServer(type,name)
    local cmd = CampChangeNameCmd.new()
    if type == 1 then
        cmd:initWithName("skyFightHandler.campChangeName")
    else
        cmd:initWithName("skyGameHandler.campChangeName")
    end
    cmd:putParam("name", CCString:create(name))
    cmd:send()
end
function CampChangeNameCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    SBFCampCtrl.getInstance():changeCampName(tbl)
    SBFCampCtrl.getInstance():reqCampName()
    --CCSafeNotificationCenter:postNotification("skyFightHandler.campChangeName")
    return true
end

-- 天空战场任务 协议
local SBFCampTaskCmd = class("skyFightHandler.taskData", LuaCommandBase)
function SBFCampTaskCmd:sendServer(type)
    self.type = type
    local cmd = SBFCampTaskCmd.new()
    cmd:initWithName("skyFightHandler.taskData")
    cmd:send()
end
function SBFCampTaskCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
  
    SBFCampCtrl.getInstance():initCampTaskData(tbl)
    if self.type == 0 then
        local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampTaskView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCSafeNotificationCenter:postNotification("TASK_REFRESH")
    end
    return true
end
-- 任务领取奖励 协议
local taskRewardCmd = class("taskRewardCmd", LuaCommandBase)
function taskRewardCmd:sendServer(type,taskId,index)
    local cmd = taskRewardCmd.new()
    cmd:initWithName("skyFightHandler.taskReward")
    cmd:putParam("taskId", CCString:create(taskId))
    cmd:putParam("type", CCInteger:create(type))
    if type ~= 1 then
        cmd:putParam("index", CCInteger:create(index))
    end
    cmd:send()
end
function taskRewardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
   
    if tbl.rewardArr then
        local allRewards = {}
        for k, v in pairs(tbl.rewardArr) do
           allRewards[#allRewards + 1] = v
        end
        -- 阵营币
        if tbl.score and tonumber(tbl.score) > 0 then
           local data = {
                type = tostring(RewardTypeConfig.R_SKY_CAMP_GOLD),
                value = {
                    itemId = "36013314",
                    num = tbl.score,
                    pic = "currency.png"
                }
            }
            allRewards[#allRewards + 1] = data
        end

        createTableFlyReward(allRewards)
    end
    SBFCampCtrl.getInstance():reqCampTask(1)
   
    local scene = cc.Director:sharedDirector():getRunningScene()
    runTimeDelayFunc(scene,function()            
        CCSafeNotificationCenter:postNotification("skyFightHandler.taskReward")
    end, 1)
    return true
end

-- 战场排行 协议
local battleFieldRankCmd = class("battleFieldRankCmd", LuaCommandBase)
function battleFieldRankCmd:sendServer(groupId)
    local cmd = battleFieldRankCmd.new()
    if SkyBattlefieldController:isSkyBattlefield() then
        cmd:initWithName("skyFightHandler.battleFieldRank")
    else
        cmd:initWithName("skyGameHandler.battleFieldRank")
    end
    cmd:putParam("round", CCInteger:create(tonumber(groupId)))
    cmd:send()
end

function battleFieldRankCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
   
    CCSafeNotificationCenter:postNotification("skyFightHandler.battleFieldRank",params)
    return true
end

-- 战场个人排行
local battlePerlRankCmd = class("battlePerlRankCmd", LuaCommandBase)
function battlePerlRankCmd:sendServer(groupId)
    local cmd = battlePerlRankCmd.new()
    if SkyBattlefieldController:isSkyBattlefield() then
        cmd:initWithName("skyFightHandler.personalRank")
    else
        cmd:initWithName("skyGameHandler.personalRank")
    end
    cmd:putParam("round", CCInteger:create(tonumber(groupId)))
    cmd:send()
end
function battlePerlRankCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
   
    CCSafeNotificationCenter:postNotification("skyFightHandler.personalRank",params)
    return true
end

-- 豪华商店
local shopRankCmd = class("shopRankCmd", LuaCommandBase)
function shopRankCmd:sendServer(id)
    local cmd = shopRankCmd.new()
    cmd:initWithName("mall.data")
    cmd:putParam("mallId", CCString:create(id))
    cmd:send()
end
function shopRankCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleShopView"):create(tbl)
    PopupViewController:addPopupInView(view)
    CCSafeNotificationCenter:postNotification("GET_DATA")
    return true
end
--------------------------------- 协议请求 ---------------------------

-- 申请阵营面板消息
function SBFCCommands:reqCampStageInfo(data)
    CampStageInfoCmd:sendServer(data)
end
-- 申请 天使阵营信息
function SBFCCommands:reqAngelCamp(type)
    AngelCampCmd:sendServer(type)
end
-- 天使阵营报名排行
function SBFCCommands:reqAngelCampSigUpRank(id)
    AngelCampSignUpRank:sendServer(id)
end
-- 报名天使阵营
function SBFCCommands:reqSignIn(id)
    SignImCmd:sendServer(id)
end
-- 取消报名
function SBFCCommands:reqCancelSignIn(id)
    cancelSignImCmd:sendServer(id)
end
-- 领袖选举数据
function SBFCCommands:reqLeaderElection()
    LeaderElectionCmd:sendServer()
end
-- 请求任务数据
function SBFCCommands:reqTask()
    TaskCmd:sendServer()
end
-- 选举
function SBFCCommands:reqVote(uid)
    VoteCmd:sendServer(uid)
end
-- 模糊搜索
function SBFCCommands:reqPresentSearch(name)
    electViewSearch:sendServer(name)
end
-- 科技
function SBFCCommands:reqScienceInfo()
    ScienceCmd:sendServer(0)
end
-- 科技升级
function SBFCCommands:reqScienceUpLevel(id)
    ScienceUpLevelCmd:sendServer(id)
end
-- 申请官员任命面板数据
function SBFCCommands:reqAppointOfficerData()
    AppointOfficerDataCmd:sendServer()
end
-- 任命官员
function SBFCCommands:reqAppointOfficer(cancle,id)
    AppointOfficerCmd:sendServer(cancle,id)
end
-- 阵营
function SBFCCommands:reqCampDetail(type)
    SBFCampDetailCmd:sendServer(type)
end
-- 阵营任务
function SBFCCommands:reqCampTask(type)
    SBFCampTaskCmd:sendServer(type)
end
-- 领取任务奖励
function SBFCCommands:reqTaskRewardCmd(type,taskId,index)
    taskRewardCmd:sendServer(type,taskId,index)
end
-- 阵营改名
function SBFCCommands:reqCampChangeNameCmd(type,name)
    CampChangeNameCmd:sendServer(type,name)
end

function SBFCCommands:reqRankData(groupId)
    battleFieldRankCmd:sendServer(groupId)
end

function SBFCCommands:reqPersonData(groupId)
    battlePerlRankCmd:sendServer(groupId)
end

function SBFCCommands:reqShopData(id)
    shopRankCmd:sendServer(id)
end

return SBFCCommands