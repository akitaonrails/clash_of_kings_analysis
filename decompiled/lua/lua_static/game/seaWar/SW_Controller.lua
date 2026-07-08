--[[ 
    神秘海域
    @author: Awen
 ]]
local SW_Controller = class("SW_Controller")
local instance = instance or nil

local SWMainState = {
    SA_STATE_MAIN_MATCH = "match", -- 匹配阶段
    SA_STATE_MAIN_KVK = "kvk", -- 势力争夺
    SA_STATE_MAIN_PVE = "pve", -- 龙之试炼
    SA_STATE_MAIN_KS_VS_KS = "ks_vs_ks", -- 海王之战
}

local SWSubState = {
    SA_STATE_KVK_RES = "kvk_res", -- 采矿阶段
    SA_STATE_KVK_MOSTER = "kvk_monster", --打怪阶段
    SA_STATE_KVK_BOSS = "kvk_boss", -- 击杀boss阶段
    SA_STATE_KVK_KING = "kvk_king", -- 海王争夺阶段
    SA_STATE_KVK_AWARD = "kvk_award", -- 海王争夺结算阶段
    SA_STATE_PVE_BOSS_1 = "pve_boss_1", -- 击杀boss1状态
    SA_STATE_PVE_BOSS_2 = "pve_boss_2", -- 击杀boss2状态
    SA_STATE_PVE_BOSS_3 = "pve_boss_3", -- 击杀boss3状态
    SA_STATE_PVE_BOSS_4 = "pve_boss_4", -- 击杀boss4状态
    SA_STATE_KSVSKS_FIGHT = "ksvsks_fight", -- 海域 KSVKS 子状态机  争夺状态
}

local SWStateDes = {
    match = "80000021",
    kvk_res = "9201137",
    kvk_monster = "9201138",
    kvk_boss = "9201136",
    kvk_king = "80000022",
    kvk_award = "80000023",
    over = "80000137",
    pve_boss_1 = "80000048",
    pve_boss_2 = "80000047",
    pve_boss_3 = "80000088",
    pve_boss_4 = "80000049",
    pve_award = "80000142",
    pve_over = "80000253",
    ksvsks_prepare = "80000254",
    ksvsks_init = "80000256",
    ksvsks_fight = "80000138",
    ksvsks_award = "80000259",
    kvk = "80000022",
    pve = "80000132",
    ks_vs_ks = "80000138",
}

local SWSubStateRankKey = {
    kvk_res = "SeeAreaResActivitySyncRank",
    kvk_monster = "SeeAreaMonsterActivitySyncRank",
    kvk_boss = "SeeAreaBossActivitySyncRank",
    kvk_king = "SeeAreaKingActivitySyncRank",

    ksvsks_fight = "SeeAreaKingActivitySyncRank",
}

local SWSubPhaseRankData = {
    {title="80000022", type =1, process=-1},
    {phase=SWSubState.SA_STATE_KVK_RES, type =2, process=0, 
        spePara={cmd="seeAreaWorld.sa_kvk_rank_view", pName="rankName", pValue="resKvkRank", rankId="35366054"}},
    {phase=SWSubState.SA_STATE_KVK_MOSTER, type =2, process=0,
        spePara={cmd="seeAreaWorld.sa_kvk_rank_view", pName="rankName", pValue="monsterKvkRank", rankId="35366055"}},
    {phase=SWSubState.SA_STATE_KVK_BOSS, type =2, process=0,
        spePara={cmd="saserverrank.bossrank", pName="boss_type", pValue="sa_kvk_boss", rankId="35366056"}},
    {phase=SWSubState.SA_STATE_KVK_KING, type =2, process=0,
        spePara={cmd="seeAreaWorld.sa_kvk_rank_view", pName="rankName", pValue="kingKvkRank", rankId="35366057"}},
    {title="80000132", type =1, process=-1},
    {phase=SWSubState.SA_STATE_PVE_BOSS_1, type =2, process=0,
        spePara={cmd="saserverrank.bossrank", pName="boss_type", pValue="sa_pve_boss_1", rankId="35366058"}},
    {phase=SWSubState.SA_STATE_PVE_BOSS_2, type =2, process=0,
        spePara={cmd="saserverrank.bossrank", pName="boss_type", pValue="sa_pve_boss_2", rankId="35366059"}},
    {phase=SWSubState.SA_STATE_PVE_BOSS_3, type =2, process=0,
        spePara={cmd="saserverrank.bossrank", pName="boss_type", pValue="sa_pve_boss_3", rankId="35366060"}},
    {phase=SWSubState.SA_STATE_PVE_BOSS_4, type =2, process=0,
        spePara={cmd="saserverrank.bossrank", pName="boss_type", pValue="sa_pve_boss_4", rankId="35366061"}},
    {title="80000138", type =1, process=-1},
    {phase=SWSubState.SA_STATE_KSVSKS_FIGHT, type =2, process=0,
        spePara={cmd="seeAreaFightKing.sa_ksvks_rank_view", pName="rankName", pValue="userKsvksRank", rankId="35366063"}},
}

local SWCampAuth = {
    SA_CAMP_APPLY_NO = 0,
    SA_CAMP_APPLY = 1,
    SA_CAMP_APPLY_PASS_MAN = 2,
    SA_CAMP_APPLY_PASS_ELITE = 3,
    SA_CAMP_APPLY_PASS_MASTER = 4,
}

local SWFightRelation = {
    SW_Fight_OTHER = 0,
    SW_Fight_OWN_CAMP = 1,
    SW_Fight_OWN_UNION = 2,
}

local SWAllState = "match,kvk_res,kvk_monster,kvk_boss,kvk_king,kvk_award,over,pve_boss_1,pve_boss_2,pve_boss_3,pve_boss_4,pve_award,pve_over,ksvsks_prepare,ksvsks_init,ksvsks_fight,ksvsks_award"
local SWMainState = {"match","kvk","pve","ks_vs_ks"}

local SeaWarLeaveCommand = class("SeaWarLeaveCommand", LuaCommandBase)
function SeaWarLeaveCommand.create()
    local ret = SeaWarLeaveCommand.new()
    ret:initWithName("seeAreaWorld.leave")
    return ret
end

function SeaWarLeaveCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "seeAreaWorld.leave" then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)   
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end

    SceneController:call("setChangeSceneType", BattleChangeType.OwnServer)
    GameController:call("crossServerHandler", params, true)
    
    return true
end

local SeaWarEnterCommand = class("SeaWarEnterCommand", LuaCommandBase)
function SeaWarEnterCommand.create()
    local ret = SeaWarEnterCommand.new()
    ret:initWithName("seeAreaWorld.enter")
    return ret
end

function SeaWarEnterCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "seeAreaWorld.enter" then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)   
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        if tbl.errorCode == "E100293" then -- 伤兵治疗跳转到急救帐篷
            PopupViewController:call("forceClearAll", true)
            CCCommonUtilsForLua.jumpToTarget(1, "411000")
        end
        return true
    end
    
    SceneController:call("setChangeSceneType", BattleChangeType.EkWar)
    GameController:call("crossServerHandler", params, true)
    return true
end

function SW_Controller.getInstance()
    if not instance then 
        instance = SW_Controller.new() 
    end
    return instance
end

function SW_Controller:ctor()
    self.curMain = ""
    self.curMainEndTime = 0
    self.curSub1 = ""
    self.curSubEndTime1 = 0
    self.curSub2 = ""
    self.curSubEndTime2 = 0
    self.surplusSubFSM = {}
    self.kingdomTask = {}
    self.userTask = {}
    self.curGroup = ""
    self.allGroup = {}
    self.ownCountryPower = 0
    self.bossData = {}
    self.kingdomRankData = {}
    self.kingInfo = {}
    self.kingAwardInfo = {}
    self.canChangeGroup = false
    self.canAward = -1
    self.eliteCanUp = true
    self.curSubStartTime = 0
    self.delayTime = 0
    self.campRankInfo = {}
    self.seaKingReward = {}
    self.saKingEnter = 0
    self.carry1v7 = false
    self.nextEvent = -1
    self:getKingTaskConfig()
    self:getPersonalTaskConfig()
    self:getPveRankReward()
    self:getSeaKingRewardConfig()
    self:getAllCampConfig()
end

function SW_Controller:purge()
    self.curMain = nil
    self.curMainEndTime = nil
    self.curSub1 = nil
    self.curSubEndTime1 = nil
    self.curSub2 = nil
    self.curSubEndTime2 = nil
    self.surplusSubFSM = nil
    self.kingdomTask = nil
    self.userTask = nil
    self.curGroup = nil
    self.curSubIndex1 = nil
    self.allGroup = nil
    self.ownCountryPower = nil
    self.personalTaskData = nil
    self.kingTaskData = nil
    self.bossData = nil
    self.kingdomRankData = nil
    self.kingInfo = nil
    self.kingAwardInfo = nil
    self.canChangeGroup = nil
    self.canAward = nil
    self.eliteCanUp = nil
    self.curSubStartTime = nil
    self.delayTime = nil
    self.campRankInfo = nil
    self.seaKingReward = nil
    self.saKingEnter = nil
    self.carry1v7 = nil
    self.nextEvent = nil
end

function SW_Controller:initData(dict) 
    -- 跑马灯
    local flyHint = dict:objectForKey("saKingGuard")
    if flyHint then
        flyHint = dictToLuaTable(flyHint)
        if flyHint.msgId and flyHint.para and flyHint.special then
            local tbl = {}
            tbl.params = {}
            tbl.params.special = flyHint.special
            tbl.tip = getLang(flyHint.msgId, unpack(flyHint.para))
            require("game.flyHint.FlyHintManager").getManager():enQueue(luaToDict(tbl))
        end
    end
end

-- 是否远征
function SW_Controller:isInExpedition()
    local isIn = false
    local getActObj = ActivityController:call("getActObj", "57155")
    if getActObj then
        isIn = ActivityController:call("getInstance"):call("getFortressStage") >=3 and
        ActivityController:call("getInstance"):call("getFortressStage") <=8
    end
    return isIn
end

function SW_Controller:createUIIcon() 
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if not CCCommonUtilsForLua:isFunOpenByKey("sa_war_map") 
    or self:isInExpedition() 
    or (isCrossServerNow() 
    and  (serverType ~= ServerType.SERVER_SEA_WAR  
        and serverType ~= ServerType.SERVER_SEA_WAR_TEST
        and serverType ~= ServerType.SERVER_SEA_WAR_KING
        and serverType ~= ServerType.SERVER_SEA_WAR_KING_TEST))then
        return 
    end
    self:tryCreateIcon()
end

function SW_Controller:tryCreateIcon()
    
    if self:isInSeaWarServerMap()  then
        UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
        UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getEliteIconConfig(), eventType = "create"})
    elseif self:isInSeaWarKingServerMap() then
        UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
        UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getEliteIconConfig(), eventType = "create"})
        UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getStatisitcsIconConfig(), eventType = "create"})
    end
end

function SW_Controller:getIconConfig()
	return {iconName = "game.seaWar.SeaWarEnterIcon", iconType = 5}
end

function SW_Controller:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getEliteIconConfig(), eventType = "destroy"})
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getStatisitcsIconConfig(), eventType = "destroy"})
end

function SW_Controller:getEliteIconConfig()
	return {iconName = "game.seaWar.SeaWarEliteIcon", iconType = 7, order = 3, scene = 'rightDown'}
end

function SW_Controller:getStatisitcsIconConfig()
	return {iconName = "game.seaWar.SeaWarStatisticsIcon", iconType = 5}
end

function SW_Controller:reqBattleFieldView(tabIndex)
    utils.requestServer("seeAreaWorld.battlefield_view",nil,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.battlefield_view", 10)
        if tbl.curMainFSM then
            self.curMain = tbl.curMainFSM.curMain
            self.curMainEndTime = atoi(tbl.curMainFSM.endTime)
        end

        self.nextEvent = atoi(tbl.nextEvent)
        
        if tbl.surplusSubFSM then
            self.surplusSubFSM = tbl.surplusSubFSM
        end

        if tbl.curSubFSM then
            self.curSub2 = tbl.curSubFSM.curSub
            self.curSubEndTime2 = atoi(tbl.curSubFSM.endTime)
            self.curSubStartTime = atoi(tbl.curSubFSM.startTime)
            self.delayTime = atoi(tbl.curSubFSM.delayTime)
        end
        self.curGroup = tbl.curGroup
        --saKingEnter 1:可进，0:没阵营不可进，2:1v7 1被踢出,7可进变1，3:1v7 1卫冕所有人出
        self.saKingEnter = atoi(tbl.saKingEnter) 
        self:updateKingdomTaskData(tbl.kingdomScore)
        self:updatePersonalTaskData(tbl.userTask)
        
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(tabIndex), "tabIndex")
        postNotification("MsgUpdateSW_MainView", dict)
    end)
end

function SW_Controller:reqMathcGroupInfo(toGroup, pos, esid, lpos)
    local  requestParam = {
		{"toGroup",CCString:create(toGroup)},
		{"pos",CCInteger:create(atoi(pos))},
        {"lpos",CCInteger:create(atoi(lpos))},
		{"esid",CCInteger:create(atoi(esid))},
	}
    utils.requestServer("seeAreaWorld.match_group_change",requestParam,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.match_group_change", 10)
        if atoi(tbl.flat) == 1 then
            LuaController:flyHint("", "", getLang("45000344"))
            self:reqBattleInfomation(1)
        else
            LuaController:flyHint("", "", getLang("164373"))
        end
    end)
end

function SW_Controller:reqBattleInfomation(tabIndex)
    utils.requestServer("seeAreaWorld.battle_information",nil,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.battle_information", 10)
        if tbl.curSub then
            self.curSub1 = tbl.curSub.curSub
            self.curSubEndTime1 = atoi(tbl.curSub.endTime)
        end

        if tbl.curSub then
            self.curSub2 = tbl.curSub.curSub
            self.curSubEndTime2 = atoi(tbl.curSub.endTime)
        end
        
        self.allGroup = tbl.group
        self.curGroup = tbl.curGroup
        self:setOwnCountryPower(tbl)
        self.canChangeGroup = tbl.cgc == "1"
        -- postNotification("MsgUpdateSW_TeamView")

        local dict = CCDictionary:create()
        dict:setObject(CCString:create(tabIndex), "tabIndex")
        postNotification("MsgUpdateSW_MainView", dict)
    end)
end

function SW_Controller:reqGetRewardByType(index)
    local  requestParam = {
		{"index",CCInteger:create(atoi(index))},
	}
    utils.requestServer("seeAreaWorld.award_user_task",requestParam,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.award_user_task", 10)
        createTableFlyReward(tbl.reward)
    end)
end

function SW_Controller:reqKingdomRankInfo()
    utils.requestServer("seeAreaWorld.sa_kvk_kingdom_rank_view",nil, nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.sa_kvk_kingdom_rank_view", 10)
        self.kingdomRankData = tbl.rank or {}
        self.canAward = atoi(tbl.canAward)
        postNotification("MsgUpdateSW_KingdomRankNode")
    end)
end

function SW_Controller:reqThroneOccupyInfo()
    utils.requestServer("seeAreaWorld.sa_kvk_kingdom_rank_view_build",nil,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.sa_kvk_kingdom_rank_view_build", 10)
        gNotifierCenter:trigger("MsgUpdateSW_ThroneOccupyInfo", tbl)
    end)
end

function SW_Controller:reqKingdomHonorData()
    utils.requestServer("seeAreaWorld.kingInfo",nil,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.kingInfo", 10)
        self.kingInfo = tbl
        postNotification("MsgUpdateSWKingdomHonorData")
    end)
end

function SW_Controller:reqKingdomAwardData()
    local cmdStr = self:isInSeaWarServerMap() and "seeAreaWorld.awardInfo" or "seeAreaFightKing.awardInfo"
    utils.requestServer(cmdStr,nil,nil,function ( tbl )
        -- dump(tbl, cmdStr, 10)
        self.kingAwardInfo = tbl
        postNotification("MsgUpdateSWKingdomAwardData")
    end)
end

function SW_Controller:reqKingdomGiveAward(awardId, serverId, name)
    local cmdStr = self:isInSeaWarServerMap() and "seeAreaWorld.giveAward" or "seeAreaFightKing.giveAward"
    local  requestParam = {
        {"awardId",CCString:create(tostring(awardId))},
        {"serverId",CCString:create(tostring(serverId))},
        {"name",CCString:create(tostring(name))}
    }
    
    utils.requestServer(cmdStr,requestParam,nil,function ( tbl )
        -- dump(tbl, cmdStr, 10)
        postNotification("NationalWarRemoveWait")
        postNotification("NationalWarRewardGiveMsg")
        LuaController:flyHint("", "", getLang("138454"))
    end, false, function ()
        postNotification("NationalWarRemoveWait")
    end)
end

-- 申请阵营
function SW_Controller:reqApplyCamp()
    utils.requestServer("seeAreaWorld.applyCamp",nil,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.applyCamp", 10)
        LuaController:flyHint("", "", getLang("115022")) 
        self:reqCampPassList()
    end)
end

-- 设置阵营
function SW_Controller:reqSetCamp(params)
    local  requestParam = {
        {"toUid",CCString:create(tostring(params.toUid))},
        {"auth",CCInteger:create(atoi(params.auth))}
    }
    utils.requestServer("seeAreaWorld.setCamp",requestParam,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.setCamp", 10)
        LuaController:flyHint("", "", getLang("45000344")) 
        if params.type == 1 then -- 申请列表
            self:reqCampApplyList()
        end
        self:reqCampPassList()
    end)
end

-- 退出阵营
function SW_Controller:reqExitCamp()
    utils.requestServer("seeAreaWorld.exitCamp",nil,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.exitCamp", 10)
        LuaController:flyHint("", "", getLang("45000344")) 
        self:reqCampPassList()
    end)
end

-- 阵营选取者列表
function SW_Controller:reqCampPassList()
    utils.requestServer("seeAreaWorld.camp_pass_list",nil,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.camp_pass_list", 10)
        gNotifierCenter:trigger("MsgUpdateSeaWarCampPassList", tbl)
    end)
end

-- 阵营申请者列表
function SW_Controller:reqCampApplyList()
    utils.requestServer("seeAreaWorld.camp_apply_list",nil,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.camp_apply_list", 10)
        gNotifierCenter:trigger("MsgUpdateSeaWarCampApplyList", tbl)
    end)
end

function SW_Controller:reqKVKKingRankReward()
    utils.requestServer("seeAreaWorld.award_kvk_king_rank",nil, nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.award_kvk_king_rank", 10)
        createTableFlyReward(tbl.reward)
        self:reqKingdomRankInfo()
    end)
end

-- ksvsks阶段阵营信息
function SW_Controller:reqFightKingCampInfo()
    utils.requestServer("seeAreaFightKing.camp_info",nil, nil,function ( tbl )
        -- dump(tbl, "seeAreaFightKing.camp_info", 10)
        self.campRankInfo = {}
        self.carry1v7 = tbl.carry1v7 == "1"
        for k, v in ipairs(tbl.campArr or {}) do
            v.isSelfCamp = v.campId == tbl.selfCampId
            v.carry1v7 = self.carry1v7
            v.tag = string.sub(v.unionId, 6, 6)
            table.insert(self.campRankInfo, v)
        end
        table.sort(self.campRankInfo, function (a, b)
            if a.tag == b.tag then
                return atoi(a.pos) < atoi(b.pos)
            else
                return a.tag > b.tag
            end
        end)
        postNotification("MsgUpdateSW_CampRankNode")
    end)
end

-- ksvsks阶段更换阵营
function SW_Controller:reqFightKingChangeCampUnion(params)
    local requestParam = {{"toUnion",CCString:create(tostring(params.toUnion))},}
    utils.requestServer("seeAreaFightKing.change_camp_union",requestParam, nil,function ( tbl )
        -- dump(tbl, "seeAreaFightKing.change_camp_union", 10)
        if tbl.flag == "1" then
            LuaController:flyHint("", "", getLang("164825")) 
            self:reqFightKingCampInfo()
        else
            LuaController:flyHint("", "", getLang("E000000")) 
        end
    end)
end

-- 阵营统计详情
function SW_Controller:reqFightKingRankInfo(key)
    local requestParam = {{"rankName",CCString:create(tostring(key))},}
    utils.requestServer("seeAreaFightKing.sa_ksvks_rank_view",requestParam, nil,function ( tbl )
        -- dump(tbl, "seeAreaFightKing.sa_ksvks_rank_view", 10)
        if key == "campKsvksRank" then
            gNotifierCenter:trigger("MsgUpdateFightKingRankTabInfo", tbl)
        else
            gNotifierCenter:trigger("MsgUpdateFightKingRankInfo", tbl)
        end
    end)
end

-- 海域之王信息
function SW_Controller:reqFightKingVisitInfo()
    utils.requestServer("seeAreaFightKing.visit_info",nil, nil,function ( tbl )
        -- dump(tbl, "seeAreaFightKing.visit_info", 10)
        gNotifierCenter:trigger("MsgUpdateFightKingVisitInfo", tbl)
    end)
end

-- 参拜
function SW_Controller:reqFightKingVisit()
    utils.requestServer("seeAreaFightKing.visit",nil, nil,function ( tbl )
        -- dump(tbl, "seeAreaFightKing.visit", 10)
        LuaController:flyHint("", "", getLang("80000284")) 
        gNotifierCenter:trigger("MsgUpdateFightKingWorshipTimes", tbl)
    end)
end

-- 请求建筑占领信息
function SW_Controller:reqFightKingBuildOccupyInfo(pointId)
    local requestParam = {{"pointId",CCInteger:create(atoi(pointId))},}
    utils.requestServer("seeAreaFightKing.buildDetailInfo",requestParam, nil,function ( tbl )
        -- dump(tbl, "seeAreaFightKing.buildDetailInfo", 10)
        gNotifierCenter:trigger("MsgUpdateFightKingBuildOccupyInfo", tbl)
    end)
end

-- 请求缩略图上点占领信息
function SW_Controller:reqFightKingMapOccupyInfo()
    utils.requestServer("seeAreaFightKing.mapDetailInfo",nil, nil,function ( tbl )
        -- dump(tbl, "seeAreaFightKing.mapDetailInfo", 10)
        gNotifierCenter:trigger("MsgUpdateFightKingMapOccupyInfo", tbl)
    end)
end

-- 请求buff详情 
function SW_Controller:reqFightKingBuffInfo()
    utils.requestServer("seeAreaFightKing.buffDetailInfo",nil, nil,function ( tbl )
        -- dump(tbl, "seeAreaFightKing.buffDetailInfo", 10)
        gNotifierCenter:trigger("MsgUpdateFightKingBuffInfo", tbl)
    end)
end

-- 请求历届海王信息
function SW_Controller:requestKingHistory()
    utils.requestServer("seeAreaFightKing.historyKingInfo",nil, nil,function ( tbl )
        -- dump(tbl, "seeAreaFightKing.historyKingInfo", 10)
        gNotifierCenter:trigger("MsgUpdateKingHistoryView", tbl)
    end)
end

function SW_Controller:setOwnCountryPower(tbl)
    local ownGroup = tbl.group and tbl.group[tbl.curGroup]
    if ownGroup then
        for k, v in pairs(ownGroup) do
            for _, value in ipairs(v) do
                if atoi(value.sid) == PlayerInfoController.selfServerId then
                    self.ownCountryPower = atoi(value.score)
                    break
                end
            end
        end
    end
end

function SW_Controller:getPersonalTaskConfig()
    self.personalTaskData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("sa_person_task")
    if xmlData then
        for k, v in pairs(xmlData) do
            v.num1 = 0
            v.rewarded = 0
            table.insert(self.personalTaskData, v)
        end

        table.sort(self.personalTaskData, function (a, b)
            return atoi(a.id) < atoi(b.id)
        end)
    end
end

function SW_Controller:getKingTaskConfig()
    self.kingTaskData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("sa_task")
    if xmlData then
        for k, v in pairs(xmlData) do
            v.advance = 0
            table.insert(self.kingTaskData, v)
        end

        table.sort(self.kingTaskData, function (a, b)
            return atoi(a.id) < atoi(b.id)
        end)
    end
end

function SW_Controller:updateKingdomTaskData(kingdomScore)
    -- {state = "1", uuid = "20941000", reward = "254504", target = "1000", curPro = 1000, bottom = "0", getRewardFunc = function() end},
    -- data.state: 0,不可领，灰色；1,已领取；2,可领取，金色
    local bottom = 0
    for k, v in ipairs(self.kingTaskData) do
        v.bottom = bottom
        bottom = atoi(v.stage)
        v.curPro = atoi(kingdomScore)
        v.target = atoi(v.stage)
        v.reward = v.task_reward or ""
        v.state = "0"
        v.showType = 1
    end
end
    
function SW_Controller:updatePersonalTaskData(userTask)
    local bottom = 0
    local curScore = atoi(userTask.userScoreRecord.score)
    local task = userTask.userScoreRecord.task or {}
    local rewardConfig = userTask.userScoreRecord.rewardConfig
    local rwTbl = {}
    if not string.isNilOrEmpty(rewardConfig) then
        local configTbl = string.split(rewardConfig, "|") 
        for k, v in ipairs(configTbl) do
            local strTbl = string.split(v, ";") 
            local tmp = {
                id = strTbl[1],
                target_num = strTbl[2],
                reward = strTbl[3],
            }
            table.insert(rwTbl, tmp)
        end
    end
    for k, v in ipairs(self.personalTaskData) do
        v.bottom = bottom
        bottom = atoi(v.target_num)
        v.curPro = curScore
        v.target = atoi(v.target_num)
        v.reward = v.task_reward or ""
        v.state = v.curPro >= v.target and "2" or "0"
        v.getRewardFunc = function() 
                            self:reqGetRewardByType(v.task_type)
                        end
        table.sort(task, function (a, b)
            return atoi(a.id) < atoi(b.id)
            
        end)
        
        for _, value in ipairs(task) do
            if v.task_type == value.id then
                if value.state == "2" then
                    v.state = "1"
                end
                break
            end
        end

        for _, value in ipairs(rwTbl) do
            if v.task_type == value.id then
                v.target = atoi(value.target_num)
                v.reward = value.reward
                break
            end
        end
    end
end

function SW_Controller:getGroupRewardTable()
    local goodsShow = {}
    for k=1, 6 do
        local rd = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sea_war", string.format("k%d",k))
        table.insert(goodsShow, #goodsShow+1, rd)
    end
    return goodsShow
end

function SW_Controller:getStateDes(state)
    return SWStateDes[state] or ""
end

function SW_Controller:getSubStateRankKey(state)
    return SWSubStateRankKey[state] or ""
end

function SW_Controller:getMainState()
    return SWMainState
end

function SW_Controller:getSubState()
    return SWSubState
end

function SW_Controller:getCampAuth()
    return SWCampAuth
end

function SW_Controller:getFightRelationEnum()
    return SWFightRelation
end

-- 离开国战服
function SW_Controller:leaveSeaWarServer()
    -- 提示时间
    local function confirmFunc()
        local SeaWarLeaveCommand = SeaWarLeaveCommand.create()
        SeaWarLeaveCommand:send()
        GameController:call("showWaitInterface")
    end
    local timeConfig = ActivityController:call("getInstance"):getProperty("sa_enter_cd_config") /1000
    local dialog = YesNoDialog:call("show", getLang("9200851", format_time(timeConfig)), cc.CallFunc:create(confirmFunc))
end

function SW_Controller:enterSeaWarServer()
    if PlayerInfoController:getCrossFightSrcServerId() ~= -1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115869"))
        return
    end

    local now = WorldController:call("getInstance"):call("getTime") / 1000
    if self.curSub2 == "over" 
    or self.curSub2 == "pve_over" 
    or (self.curSub2 == "kvk_res" 
       and self.delayTime > 0
       and self.curSubStartTime/1000 + self.delayTime*60 > now ) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("140179"))
        return
    end

    local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
    mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")

    if GlobalDataCtr.checkIsGreenServer() then
        local cityLimit = ActivityController:call("getInstance"):getProperty("sa_lv_limit")
        if cityLimit and mainCityLv < cityLimit then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200787",cityLimit))
            return
        end
    else
        if mainCityLv < 35 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000156"))
            return
        end
	end
    
    local function confirmFunc()
        local SeaWarEnterCommand = SeaWarEnterCommand.create()
        SeaWarEnterCommand:send()
        GameController:call("showWaitInterface")
    end
    
    local now = WorldController:call("getInstance"):call("getTime") / 1000
    local endTime = ActivityController:call("getInstance"):getProperty("sa_enter_cd") /1000
    if now < endTime then
        local str = format_time(endTime - now)
        local dialog = YesNoDialog:call("show", getLang("9200852", str), nil)
    else
        local dialog = YesNoDialog:call("show", getLang("140013"), cc.CallFunc:create(confirmFunc))
    end
end

function SW_Controller:isInSeaWarServerMap()
    local isIn = false
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_SEA_WAR then
        isIn = true
    end
    return isIn
end

function SW_Controller:isInSeaWarKingServerMap()
    local isIn = false
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_SEA_WAR_KING then
        isIn = true
    end
    return isIn
end

function SW_Controller:outSeaWarServerMap()
    if self:isInSeaWarServerMap() == true 
    or self:isInSeaWarKingServerMap() == true then
        self:leaveSeaWarServer()
    else
        if SceneController:call("getCurrentSceneId") ~= 11 then
            SceneController:call("gotoScene", 11)
        end
        PopupViewController:call("forceClearAll", true)
        if pos ~= nil then
            WorldMapView:call("gotoTilePoint", pos)
        end
    end
end

function SW_Controller:gotoSeaWarServerMap(pos)
    if self.curSub2 == "match" 
    or self.curSub2 == "ksvsks_prepare" 
    or self.curSub2 == "ksvsks_init" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("140179"))
        return
    end

    if self.curSub2 == "ksvsks_fight"
        or self.curSub2 == "ksvsks_award" then
        local tips = ""
        if self.saKingEnter == 0 then
            tips = "80000279"
        elseif self.saKingEnter == 2 then
            tips = "80000286"
        elseif self.saKingEnter == 3 then
            tips = "80000287"
        end
        if tips ~= "" then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang(tips))
            return
        end
    end

    local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
    mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    local cityLimit = ActivityController:call("getInstance"):getProperty("sa_lv_limit")
	if cityLimit and mainCityLv < cityLimit then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200787",cityLimit))
    else
        if self:isInSeaWarServerMap() == false 
        and self:isInSeaWarKingServerMap() == false then
            self:enterSeaWarServer()
        else
            if pos ~= nil then
                if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
                    WorldMapView:call("gotoTilePoint", pos)
                else
                    local point = WorldController:call("getIndexByPoint", pos)
                    SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, point)
                end
            else
                if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
                    
                else
                    local index = WorldController:call("getIndexByPoint", WorldController:call("getInstance"):getProperty("selfPoint"))
                    SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
                end
            end
            PopupViewController:call("forceClearAll", true)
        end
    end
end

function SW_Controller:getStateIndex(state)
    local stateStrTbl = string.split(SWAllState, ",")
    local idx = table.findVar(stateStrTbl, state)
    return idx or 1
end

function SW_Controller:isInSpecialState(state)
    local stateIndex = self:getStateIndex(state)
    local curIndex = self:getStateIndex(self.curSub2)
    return curIndex >= stateIndex
end

function SW_Controller:getSWSubPhaseRankData(parent)
    -- local hasGetData = false
    local stateStrTbl = string.split(SWAllState, ",")
    local curIndex = 1
    local stateTbl = {}
    for k, v in ipairs(stateStrTbl) do
        if v == self.curSub2 then
            curIndex = k
        end
        stateTbl[v] = k
    end
    
    for k, v in ipairs(SWSubPhaseRankData) do
        v.parent = parent
        if v.type == 2 then
            v.process = 0
            v.title = self:getStateDes(v.phase)
            v.rankKey = SWSubStateRankKey[v.phase]
            if curIndex == stateTbl[v.phase] then
                v.process = 1
            elseif curIndex > stateTbl[v.phase] then
                v.process = 2
            end
        end
    end
    return SWSubPhaseRankData
end

function SW_Controller:getSWAllState()
    local stateStrTbl = string.split(SWAllState, ",")
    local config = {
        {des="80000065", picBg="BG_csm_door_pve.png", pic="longtan_1.png"},
        {des="80000066", picBg="BG_csm_door_pvp_alive.png", pic="longtan_2.png"},
        {des="80000067", picBg="BG_csm_door_pvp_dead.png", pic="longtan_3.png"},
        {des="80000068", picBg="BG_csm_door_pve.png", pic="longtan_1.png"},
        {des="80000069", picBg="BG_csm_door_pvp_alive.png", pic="longtan_2.png"},
        {des="80000070", picBg="BG_csm_door_pvp_dead.png", pic="longtan_3.png"},
        {des="80000139", picBg="BG_csm_door_pvp_dead.png", pic="longtan_3.png"},
        {des="80000071", picBg="BG_csm_door_pve.png", pic="longtan_1.png"},
        {des="80000073", picBg="BG_csm_door_pvp_alive.png", pic="longtan_2.png"},
        {des="80000072", picBg="BG_csm_door_pvp_dead.png", pic="longtan_3.png"},
        {des="80000074", picBg="BG_csm_door_pvp_alive.png", pic="longtan_1.png"},
        {des="80000143", picBg="BG_csm_door_pvp_alive.png", pic="longtan_2.png"},
        {des="80000140", picBg="BG_csm_door_pvp_alive.png", pic="longtan_3.png"},

        {des="80000255", picBg="BG_csm_door_pvp_alive.png", pic="longtan_1.png"}, -- ksvsks_prepare
        {des="80000257", picBg="BG_csm_door_pvp_dead.png", pic="longtan_2.png"},
        {des="80000258", picBg="BG_csm_door_pve.png", pic="longtan_3.png"},
        {des="80000260", picBg="BG_csm_door_pvp_alive.png", pic="longtan_1.png"},
    }
    if GlobalDataCtr.checkIsGreenServer() then
		config[1].des = "80000498"
	end
    local stateTbl = {}
    for k, v in ipairs(stateStrTbl) do
        local data = {
            title = self:getStateDes(v),
            des = config[k].des,
            picBg = config[k].picBg,
            pic = config[k].pic,
            isCur = self.curSub2 == v,
        }
        table.insert(stateTbl, data)
    end
    return stateTbl
end

function SW_Controller:getGroupIndex(group)
    local groupTag = {
        "s", "a", "b", "c", "d", "e"
    }
    local index = 1
    for k, v in ipairs(groupTag) do
        if v == group then
            index = k
            break
        end
    end
    return index
end

function SW_Controller:getRankRewardIdByGroup(id)
    local rewardIdStr = CCCommonUtilsForLua:getPropByIdGroup("ranking_display", id, "rewardId")
    local tableStr = CCCommonUtilsForLua:getPropByIdGroup("ranking_display", id, "rewardTbl")

    local index = self:getGroupIndex(self.curGroup)
    local rewardIdTbl = string.split(rewardIdStr, ";")
    local rewardId = rewardIdTbl[index] or ""
    return rewardId, tableStr
end

function SW_Controller:getRankRewardData(id, tipsDes)
    local rewardId, tableStr = self:getRankRewardIdByGroup(id)
    local rwId = CCCommonUtilsForLua:call("getPropByIdGroup", tableStr, rewardId, "reward")
    local rankRwData = {}
    local rwdTab = string.split(rwId, "|")
    for i = 1, #rwdTab do
        local rwdItem = string.split(rwdTab[i], ";")
        if #rwdItem >= 2 then
            local rwdIdx = string.split(rwdItem[1], "-")
            if #rwdIdx >= 2 then
                rankRwData[i] = {min = tonumber(rwdIdx[1]), max = tonumber(rwdIdx[2]), rewardId = rwdItem[2]}
            elseif #rwdIdx >= 1 then
                rankRwData[i] = {min = tonumber(rwdIdx[1]), max = tonumber(rwdIdx[1]), rewardId = rwdItem[2]}
            end
        end
    end
    
    local function doRefresh()
		local found = false
		local index = 0
        local idx = 1
		local rewardTab = {}
		for i = 1, #(rankRwData or {}) do
			local left = atoi(rankRwData[i].min)
			local right = atoi(rankRwData[i].max)
			if not found then
				if left <= idx and idx <= right then
					found = true
					index = #rewardTab
				end
			end

			local titleStr = ""
			if left ~= right then
				titleStr = getLang("221119", tostring(left), tostring(right))
			else
				titleStr = getLang("221121", tostring(left))
			end
			rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
			local rwd = GlobalData:call("getCachedRewardData", rankRwData[i].rewardId)
			local rwdData = arrayToLuaTable(rwd)
			for _, v in pairs(rwdData) do
				rewardTab[#rewardTab + 1] = v
			end
		end
		local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, index, getLang("140041"), tipsDes)
		PopupViewController:call("addPopupView", view)
	end

	local rewards = {}
	for i = 1, #(rankRwData or {}) do
		rewards[#rewards+1] = rankRwData[i].rewardId
	end

	XEvtTimer:getMultiReward(rewards, function()
        for i = 1, #rewards do
        	XEvtTimer:getRewardById(rewards[i], function()
        	end)
        end

        doRefresh()
	end)
end

function SW_Controller:getBuyTimesGiftId()
    local giftStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sea_war", "k7")
    -- giftStr = "767911,80000178,1|767912,80000179,10"
    return string.split(giftStr, "|")
end

function SW_Controller:getChangeGroupCost()
    local k8 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sea_war", "k8")
    return k8
end

function SW_Controller:getArrIndexByAuth(auth, myauth)
    local index = 3
    if myauth > 0 then
        if auth == SWCampAuth.SA_CAMP_APPLY_PASS_MASTER then
            index = 1
        elseif auth == SWCampAuth.SA_CAMP_APPLY_PASS_ELITE 
        or auth == SWCampAuth.SA_CAMP_APPLY_PASS_MAN then
            index = 2
        else
            index = 4
        end
    end
    return index
end

function SW_Controller:fireEventRef( key, dict )
	if key == "warState" then
		dict:setObject(CCString:create(self.curSub2), "warState")
    elseif key == "canTp" then
        local pt = dictToLuaTable(dict)
        local k19 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sea_war", "k19")
        -- k19 = "590,590|610,610"
        if pt.x and pt.y and not string.isNilOrEmpty(k19) then
            local canTp = true
            local pointStr = string.split(k19, "|")
            local maxX,minX,maxY,minY = 0, 1201, 0, 1201
            for k, v in ipairs(pointStr) do
                local vTbl = string.split(v, ",")
                maxX = math.max(maxX, atoi(vTbl[1]))
                minX = math.min(minX, atoi(vTbl[1]))
                maxY = math.max(maxY, atoi(vTbl[2]))
                minY = math.min(minY, atoi(vTbl[2]))
            end
            canTp = atoi(pt.x) > maxX 
                    or atoi(pt.x) < minX 
                    or atoi(pt.y) > maxY 
                    or atoi(pt.y) < minY
            dict:setObject(CCString:create(tostring(canTp)), "canTp")
        end
	end
end

function SW_Controller:getPointLuaMap(cityIndex)
    return self.bossLuaMap and self.bossLuaMap[tostring(cityIndex)]
end

function SW_Controller:setPointLuaMap(cityIndex, luaMap)
    if table.isNilOrEmpty(self.bossLuaMap) then
        self.bossLuaMap = {}
    end
    self.bossLuaMap[tostring(cityIndex)] = luaMap
end

function SW_Controller:getPveRankReward()
    self.pveBuffShow = {}
    for k=11, 18 do
        local buffStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sea_war", string.format("k%d",k))
        local buffTbl = string.split(buffStr, "|")
        local tmpBuff = {}
        for _, v in ipairs(buffTbl) do
            local tbl = string.split(v, ",")
            local tmp = {
                buff_dialog = tbl[1],
                buff_num = tbl[2],
                buff_type = tbl[3],
                showType = 2,
            }
            table.insert(tmpBuff, #tmpBuff+1, tmp)
        end
        table.insert(self.pveBuffShow, #self.pveBuffShow+1, tmpBuff)
    end
end

function SW_Controller:isEliteCanOp()
    return  self.curSub1 == "kvk_award" 
            or self.curSub1 == "pve_award" 
            or self.curSub2 == "kvk_award" 
            or self.curSub2 == "pve_award"
end

function SW_Controller:refreshCurSub(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.curSub then
        self.curSub1 = tbl.curSub
        self.curSub2 = tbl.curSub
    end
end

function SW_Controller:setIsEliteCanUp(nowNum, maxNum)
    self.eliteCanUp = nowNum < maxNum
end

function SW_Controller:getIsEliteCanUp()
    return self.eliteCanUp
end

-- 阵营对应的海岛
function SW_Controller:getAllCampConfig()
    self.camConfig = {}
    local campStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sea_war", "k27")
    -- campStr = "E;80000034;40;40|S;80000036;600;40|W;80000038;1100;40|N;80000040;40;600|SE;80000035;1100;600|SW;80000037;40;1100|NE;80000041;600;1100|NW;80000039;1100;1100"
    local strTbl = string.split(campStr,"|")
    for k, v in ipairs(strTbl) do
        local tmp = string.split(v, ";")
        table.insert(self.camConfig, {
            index = k,
            tag = tmp[1],
            name = tmp[2],
            x =  tmp[3],
            y =  tmp[4],
        })
    end
end

function SW_Controller:getUnionNameById(unionId)
    local tag = string.sub(unionId, 6, 6)
    local nameTbl = {"80000241", 
                     "80000242", 
                     "80000243",
                     "80000244", 
                     "80000245", 
                     "80000246",
                     "80000247",
                     "80000324"}
    local name = tag == "k" and getLang("80000239") or (getLang(nameTbl[atoi(tag)]))
    return name
end

-- 每个组对应的海域之王奖励
function SW_Controller:getSeaKingRewardConfig()
    self.seaKingReward = {}
    for k=21, 26 do
        local value = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sea_war", string.format("k%d",k))
        -- value = "36006100;211453;214245;36008825;211426|211426|1"
        table.insert(self.seaKingReward, #self.seaKingReward+1, value)
    end
end

function SW_Controller:getFightRelation(campId, unionId)
    local ownCampId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("saCampId")
    local ownUnionId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("saUnionId")
    local fightRelation = SWFightRelation.SW_Fight_OTHER
    if campId == ownCampId then
        fightRelation = SWFightRelation.SW_Fight_OWN_CAMP
    else 
        if unionId == ownUnionId then
            fightRelation = SWFightRelation.SW_Fight_OWN_UNION
        end
    end
    return fightRelation
end

function SW_Controller:getFightRelationConfig(fightRelation)
    local arr = {
        [0] = {pic="SeaWar1_1.png", color=cc.c3b(220,20,60)},
        [1] = {pic="SeaWar1_3.png", color=cc.c3b(86,229,120)},
        [2] = {pic="SeaWar1_2.png", color=cc.c3b(0,191,255)},
    }
    return arr[fightRelation]
end

function SW_Controller:getCampConfigById(campId)
    local pos = 1
    if not table.isNilOrEmpty(self.campRankInfo) then
        for k, v in ipairs(self.campRankInfo) do
            if v.campId == campId then
                pos = atoi(v.pos) + 1
                break
            end
        end
    end
    return self.camConfig[pos] or {}
end

function SW_Controller:getCampPicById(campId)
    local config = self:getCampConfigById(campId)
    local tag = config.tag
    return string.format("SeaWar_D_%s.png", tag)
end

function SW_Controller:getCampNameById(campId)
    local config = self:getCampConfigById(campId)
    local name = config.name
    return getLang(name)
end

function SW_Controller:updateCampOccupyNode(campId, unionId, spr1, spr2, lable)
    local fightRelation = self:getFightRelation(campId, unionId)
    local config = self:getFightRelationConfig(fightRelation)
    local pic1 = config.pic
    local pic2 = self:getCampPicById(campId)
    local color = config.color
    if pic1 and spr1 then
        spr1:setSpriteFrame(CCLoadSprite:call("getSF", pic1))
    end
    if pic2 and spr2 then
        spr2:setSpriteFrame(CCLoadSprite:call("getSF", pic2))
    end
    if lable then
        lable:setColor(color)
    end
end

function SW_Controller:getClientShowPoint(num)
    local k28 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sea_war", "k28")
    -- k28 = "10000;0.3"
    local ratioTbl = string.split(k28, ";")
    if not table.isNilOrEmpty(ratioTbl) then
        local baseNum = atoi(ratioTbl[1])
        local ratio = atoi(ratioTbl[2])
        if num > baseNum then
            num = baseNum + math.floor((num - baseNum) * ratio)
        end
    end
    return num
end

function SW_Controller:getSeaWarKingBuildName(index)
    local name = ""
    local xmlData = CCCommonUtilsForLua:getGroupByKey('sa_king_building')
    for i, v in pairs(xmlData) do
        local x = atoi(v.x)
        local y = atoi(v.y)
        local pt = WorldController:call("getPointByIndex", tonumber(index))
        if pt.x == x and pt.y == y then
            name = v.building_dialog
            break
        end
    end
    return name;
end

function SW_Controller:getNextMainStateDes(state)
    local des = ""
    local nextK = 0
    for k, v in ipairs(SWMainState) do
        if v == state then
            nextK = k + 1
        end
    end
    if SWMainState[nextK] then
        des = self:getStateDes(SWMainState[nextK])

    end
    return des
end

return SW_Controller