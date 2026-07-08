--世界争霸赛事控制类
local MatchController = class("MatchController")

local s_MatchInstance = nil

--房间类型
local RoomEnum =
{
    Idle = 0,  --未选择
    High = 1, --顶级场
    Middle = 2, --中级场
    Low = 3, --低级场
}

--比赛类型
local MatchEnum =
{
    Normal = 1, --正规赛
    Fun = 2, --娱乐赛
}

--正规比赛阶段
local StageEnum =
{
    Organ = 1, --组队期
    Local = 2, --王国赛
    Group = 3, --小组赛
    Knock = 4, --淘汰赛
}

------command------
--主状态数据
local InfoCmd = class("InfoCmd", LuaCommandBase)
function InfoCmd:create(show, funMode)
    local ret = InfoCmd.new()
    ret:initWithName("worldCraft.info")
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
    ret.show = show
	return ret
end

function InfoCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    -- dump(tbl, "InfoCmd")
    s_MatchInstance:parseData(tbl, self.show)

    return true
end

--报名
local ApplyCmd = class("ApplyCmd", LuaCommandBase)
function ApplyCmd:create(room, funMode)
    local ret = ApplyCmd.new()
    ret:initWithName("worldCraft.apply")
    ret:putParam("room", CCInteger:create(atoi(room)))
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function ApplyCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    s_MatchInstance:parseData(tbl, true)

    return true
end

--队列列表
local TeamListCmd = class("TeamListCmd", LuaCommandBase)
function TeamListCmd:create(funMode)
    local ret = TeamListCmd.new()
    ret:initWithName("worldCraft.teamList")
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function TeamListCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    dump(tbl, "TeamListCmd")
    CCSafeNotificationCenter:postNotification("msg.craft.teamList", params)
    return true
end 

--搜索队伍
local SearchTeamCmd = class("SearchTeamCmd", LuaCommandBase)
function SearchTeamCmd:create(key, funMode)
    local ret = SearchTeamCmd.new()
    ret:initWithName("worldCraft.searchTeam")
    ret:putParam("key", CCString:create(key))
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function SearchTeamCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    CCSafeNotificationCenter:postNotification("msg.craft.teamList", params)
    return true
end 

--创建队伍
local CreateTeamCmd = class("CreateTeamCmd", LuaCommandBase)
function CreateTeamCmd:create(funMode, timeIndex)
    local ret = CreateTeamCmd.new()
    ret:initWithName("worldCraft.createTeam")
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
    if timeIndex then
        ret:putParam("timeIndex", CCString:create(tostring(timeIndex)))
    end
	return ret
end

function CreateTeamCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    if tbl.infoDic.funMode then
        s_MatchInstance:parseData4Fun(tbl.fun)
    end

    CCSafeNotificationCenter:postNotification("msg.craft.createTeam", params)
    return true
end 

--我的队伍
local MyTeamCmd = class("MyTeamCmd", LuaCommandBase)
function MyTeamCmd:create(funMode)
    local ret = MyTeamCmd.new()
    ret:initWithName("worldCraft.myTeam")
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function MyTeamCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "MyTeamCmd")
    CCSafeNotificationCenter:postNotification("msg.craft.myTeam", params)
    return true
end 

--队伍改名
local SignNameCmd = class("SignNameCmd", LuaCommandBase)
function SignNameCmd:create(tname, funMode)
    local ret = SignNameCmd.new()
    ret:initWithName("worldCraft.signName")
    ret:putParam("tname", CCString:create(tname))
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function SignNameCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "SignNameCmd")
    CCSafeNotificationCenter:postNotification("msg.craft.signName", params)
    return true
end 

--战斗记录
local TeamRecordCmd = class("TeamRecordCmd", LuaCommandBase)
function TeamRecordCmd:create()
    local ret = TeamRecordCmd.new()
    ret:initWithName("worldCraft.teamRecord")
	return ret
end

function TeamRecordCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    CCSafeNotificationCenter:postNotification("msg.craft.teamRecord", params)
    return true
end 

--申请队伍
local ApplyTeamCmd = class("ApplyTeamCmd", LuaCommandBase)
function ApplyTeamCmd:create(uuid, funMode)
    local ret = ApplyTeamCmd.new()
    ret:initWithName("worldCraft.applyTeam")
    ret:putParam("uuid", CCString:create(uuid))
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function ApplyTeamCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    CCSafeNotificationCenter:postNotification("msg.craft.applySuccess", params)
    return true
end 

--取消申请
local CancelApplyCmd = class("CancelApplyCmd", LuaCommandBase)
function CancelApplyCmd:create(uuid, funMode)
    local ret = CancelApplyCmd.new()
    ret:initWithName("worldCraft.cancelApply")
    ret:putParam("uuid", CCString:create(uuid))
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function CancelApplyCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    CCSafeNotificationCenter:postNotification("msg.craft.cancelSuccess", params)
    return true
end 

--移出队伍
local ExpireMemberCmd = class("ExpireMemberCmd", LuaCommandBase)
function ExpireMemberCmd:create(uid, funMode)
    local ret = ExpireMemberCmd.new()
    ret:initWithName("worldCraft.expireMember")
    ret:putParam("uid", CCString:create(uid))
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function ExpireMemberCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    CCSafeNotificationCenter:postNotification("msg.craft.expireMember", params)
    return true
end 

--解散队伍
local DismissTeamCmd = class("DismissTeamCmd", LuaCommandBase)
function DismissTeamCmd:create(funMode)
    local ret = DismissTeamCmd.new()
    ret:initWithName("worldCraft.dismissTeam")
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function DismissTeamCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    CCSafeNotificationCenter:postNotification("msg.craft.dismissTeam", params)
    return true
end

--离开队伍
local LeaveTeamCmd = class("LeaveTeamCmd", LuaCommandBase)
function LeaveTeamCmd:create(funMode)
    local ret = LeaveTeamCmd.new()
    ret:initWithName("worldCraft.leaveTeam")
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function LeaveTeamCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    CCSafeNotificationCenter:postNotification("msg.craft.leaveTeam", params)
    return true
end 

--查看申请列表
local CheckApplyCmd = class("CheckApplyCmd", LuaCommandBase)
function CheckApplyCmd:create(funMode)
    local ret = CheckApplyCmd.new()
    ret:initWithName("worldCraft.checkApply")
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function CheckApplyCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "CheckApplyCmd")
    CCSafeNotificationCenter:postNotification("msg.craft.applyList", params)
    return true
end 

--同意申请
local AgreeApplyCmd = class("AgreeApplyCmd", LuaCommandBase)
function AgreeApplyCmd:create(uuid, funMode)
    local ret = AgreeApplyCmd.new()
    ret:initWithName("worldCraft.agreeApply")
    ret:putParam("uuid", CCString:create(uuid))
    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end
	return ret
end

function AgreeApplyCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    CCSafeNotificationCenter:postNotification("msg.craft.agreeApply", params)
    return true
end 

--拒绝申请
local RefuseApplyCmd = class("RefuseApplyCmd", LuaCommandBase)
function RefuseApplyCmd:create(uuid, all, funMode)
    local ret = RefuseApplyCmd.new()
    ret:initWithName("worldCraft.refuseApply")
    ret:putParam("uuid", CCString:create(uuid))
    ret:putParam("all", CCBool:create(all))

    if funMode then
        ret:putParam("funMode", CCBool:create(funMode))
    end

	return ret
end

function RefuseApplyCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    CCSafeNotificationCenter:postNotification("msg.craft.refuseApply", params)
    return true
end 

--王国赛选择时间
local ChooseTimeCmd = class("ChooseTimeCmd", LuaCommandBase)
function ChooseTimeCmd:create(zone)
    local ret = ChooseTimeCmd.new()
    ret:initWithName("worldCraft.chooseTime")
    ret:putParam("zone", CCString:create(zone))
	return ret
end

function ChooseTimeCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    s_MatchInstance:parseData4Local(tbl)

    CCSafeNotificationCenter:postNotification("msg.craft.chooseTime", params)
    return true
end 

--小组赛选择赛区
local ChooseZoneCmd = class("ChooseZoneCmd", LuaCommandBase)
function ChooseZoneCmd:create(zone)
    local ret = ChooseZoneCmd.new()
    ret:initWithName("worldCraft.chooseZone")
    ret:putParam("zone", CCString:create(zone))
	return ret
end

function ChooseZoneCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    s_MatchInstance:parseData4Group(tbl)

    CCSafeNotificationCenter:postNotification("msg.craft.chooseZone", params)
    return true
end 

--娱乐赛报名参赛
local FunApplyCmd = class("FunApplyCmd", LuaCommandBase)
function FunApplyCmd:create(apply)
    local ret = FunApplyCmd.new()
    ret:initWithName("worldCraft.funApply")
    ret:putParam("apply", CCBool:create(apply))
    return ret
end

function FunApplyCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end

    s_MatchInstance:parseData4Fun(tbl.fun)

    CCSafeNotificationCenter:postNotification("msg.craft.funApply", params)

    if tbl.fun and tbl.fun.applyState == "1" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201256"))
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115647"))
    end

    return true
end 

--世界争霸淘汰赛抽签
local MatchCmd = class("MatchCmd", LuaCommandBase)
function MatchCmd:create()
    local ret = MatchCmd.new()
    ret:initWithName("worldCraft.match")
	return ret
end

function MatchCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    s_MatchInstance:parseData4Kncok(tbl.knock)
    CCSafeNotificationCenter:postNotification("msg.craft.match")
    return true
end 

local RankDataCmd = class("RankDataCmd", LuaCommandBase)
function RankDataCmd:create(room)
    local ret = RankDataCmd.new()
    ret:initWithName("worldCraft.rank")
    ret:putParam("room", CCInteger:create(room))
    return ret
end

function RankDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "RankDataCmd handleReceive")

    CCSafeNotificationCenter:postNotification("msg.craft.rank", params)

    return true
end 

local TeamMemberCmd = class("TeamMemberCmd", LuaCommandBase)
function TeamMemberCmd:create(teamUid, global)
    local ret = TeamMemberCmd.new()
    ret:initWithName("worldCraft.teamMember")
    ret:putParam("teamUid", CCString:create(teamUid))
    ret:putParam("global", CCBool:create(global))
    return ret
end

function TeamMemberCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "TeamMemberCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.myTeam", params)
    return true
end 

local PresentDataCmd = class("PresentDataCmd", LuaCommandBase)
function PresentDataCmd:create()
    local ret = PresentDataCmd.new()
    ret:initWithName("worldCraft.present")
    return ret
end

function PresentDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "PresentDataCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.present", params)
    return true
end 

local DispatchCmd = class("DispatchCmd", LuaCommandBase)
function DispatchCmd:create(presentId, uid)
    local ret = DispatchCmd.new()
    ret:initWithName("worldCraft.dispatch")
    ret:putParam("presentId", CCString:create(presentId))
    ret:putParam("uid", CCString:create(uid))
    return ret
end

function DispatchCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "DispatchCmd handleReceive")

    CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000863"))
    CCSafeNotificationCenter:postNotification("msg.craft.dispatch", params)
    return true
end 

local DispatchRecordCmd = class("DispatchRecordCmd", LuaCommandBase)
function DispatchRecordCmd:create()
    local ret = DispatchRecordCmd.new()
    ret:initWithName("worldCraft.dRecord")
    return ret
end

function DispatchRecordCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "DispatchRecordCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.craft.dRecord", params)
    return true
end 

------command------

function MatchController.getInstance()
    if not s_MatchInstance then
        s_MatchInstance = MatchController.new()
    end

    return s_MatchInstance
end

function MatchController:ctor()
    -- self:initRewardConfig()
    --娱乐赛数据
    self.fun = {}
    --能否分发奖励
    self.dispath = false
    --队伍uid
    self.teamUid = ""
    --是否是队长
    self.captain = false

    self.allPlayerNum = self:getTotalPlayerNum() -- 世界榜前128
    self.m_preRankData = {} -- 世界榜排行数据
    self.selfRank = -1 -- 世界榜自己小队排名

    -- registerScriptObserver(self, self.createUIIcon, "notify_data_init_end")
end

function MatchController:initData(dict)
    if not dict then return end
    
    local params = dict:objectForKey("worldCraft")
    if params then
        local data = dictToLuaTable(params)
        
        self.teamUid = data.teamUid
        self.dispatch = (data.dispatch == "1")
        self.captain = (data.captain == "1")
    end
end

function MatchController:getRewardInfo()
    local rankRewardCfgs = CCCommonUtilsForLua:getGroupByKey("world_craft_rank_reward")

    -- 需要尽早知道rewardID包含的奖励内容
    local requestReward = {}
    for key, value in pairs(rankRewardCfgs) do
        local tempRewardData = string.split(value.rewardID, "|")
        for _, tmpRewardInfo in ipairs(tempRewardData) do
            local tempRewardVec = string.split(tmpRewardInfo, ";")
            table.insert(requestReward, tempRewardVec[1])
        end
    end
    GlobalData:call("shared"):call("requestMultiRewardData", requestReward)
end

function MatchController:initRewardConfig()
    --[[
        <1> 表1 world_craft_match_reward
            id
            roomType        顶级场/中级场/低级场，1/2/3
            matchType       正规赛/娱乐赛，1/2
            stageType       正规赛有效，王国赛/小组赛/淘汰赛，2/3/4
            matchReward     王国赛/小组赛/淘汰赛/娱乐赛下面包含的排名/胜负奖励id，即表2的id，|隔开

        <2> 表2 world_craft_rank_reward
            id
            type            0-类型为排名区间，需要startRank和endRank；1-类型为结果胜负，需要result
            startRank       type==0时有效
            endRank         type==0时有效，如果区间内只有一个排名时，可以不传递endRank或把endRank赋值为startRank
            result          type==1时有效，胜/负
            score           队伍积分（？到底是>，还是>=）
            rewardID
    ]]

    local matchRewardCfgs = CCCommonUtilsForLua:getGroupByKey("world_craft_match_reward")
    local rankRewardCfgs = CCCommonUtilsForLua:getGroupByKey("world_craft_rank_reward")

    -- 解析奖励配置
    self.m_rewardXmlData = {}
    for _, matchCfg in pairs(matchRewardCfgs) do
        local matchData = {}
        matchData.roomType = atoi(matchCfg.roomType)
        matchData.matchType = atoi(matchCfg.matchType)

        if not self.m_rewardXmlData[matchData.roomType] then
            self.m_rewardXmlData[matchData.roomType] = {}
        end

        local roomData = self.m_rewardXmlData[matchData.roomType]
        
        local canInsert = true
        -- 正规赛分为王国赛/小组赛/淘汰赛，2/3/4
        if matchData.matchType == MatchEnum.Normal then
            matchData.stageType = atoi(matchCfg.stageType)
            if matchData.stageType == 2 
            or matchData.stageType == 3 then
                canInsert = false
            end
        end

        if canInsert then
            matchData.matchReward = {}
            local rewardArr = string.split(matchCfg.matchReward, "|")
            for _, reward in ipairs(rewardArr) do
                local rewardCfg = rankRewardCfgs[reward]
                if rewardCfg then
                    local rewardData = {
                        conditionType = atoi(rewardCfg.type),
                        score = atoi(rewardCfg.score),
                        -- rewardID = rewardCfg.rewardID,
                    }
    
                    local rewardArray = {}
                    local tempRewardData = string.split(rewardCfg.rewardID, "|")
                    for _, tmpRewardInfo in ipairs(tempRewardData) do
                        local tempRewardVec = string.split(tmpRewardInfo, ";")
                        local reward = {
                            rewardID = tempRewardVec[1],
                            rewardCount = atoi(tempRewardVec[2])
                        }
                        table.insert(rewardArray, reward)
                    end
    
                    rewardData.rewardArray = rewardArray
        
                    if rewardData.conditionType == 0 then
                        rewardData.startRank = atoi(rewardCfg.startRank)
                        rewardData.endRank   = atoi(rewardCfg.endRank)
                    else
                        rewardData.result = atoi(rewardCfg.result)
                    end
        
                    table.insert(matchData.matchReward, rewardData)
                end
            end
    
            table.insert(roomData, matchData)
        end
    end

    local function cmp (a, b)
        if a and b then
            if a.matchType == b.matchType then
                if a.stageType and b.stageType then
                    return a.stageType < b.stageType
                else
                    if a.stageType then
                        return false
                    elseif b.stageType then
                        return true
                    else
                        return false
                    end
                end
            else
                return a.matchType < b.matchType
            end
        end
        return false
    end
    
    for _, roomData in pairs(self.m_rewardXmlData) do
        table.sort(roomData, cmp)
    end
end

function MatchController:getOriginRewardData(selRoom, firstOpen)
    if not self.m_originRewardData then
        self:generateOriginRewardData()
    end

    local roomType = atoi(self.roomType)
    local stage = atoi(self.stage)
    local result = self.m_originRewardData[selRoom]
    local firstOpenIdx = nil
    for index, value in ipairs(result) do
        if firstOpen and not self:notInRoom() then
            -- 赛事
            if value.cellType == 0 and roomType == value.matchType and (roomType == MatchEnum.Fun or stage == value.stageType) then
                value.isOpen = true
                firstOpenIdx = value.globalIdx
            else
                value.isOpen = false
            end
        else
            value.isOpen = false
        end
    end
    return self.m_originRewardData[selRoom]
end

function MatchController:generateOriginRewardData()
    if not self.m_rewardXmlData then
        self:initRewardConfig()
    end

    self.m_originRewardData = {}
    -- 前序遍历，转为数组
    for index, xmlData in ipairs(self.m_rewardXmlData) do
        local globalIdx = 1
        if not self.m_originRewardData[index] then -- index -> RoomEnum 1-3
            self.m_originRewardData[index] = {}
        end

        local tempOriginData = self.m_originRewardData[index]
        for _, matchInfo in ipairs(xmlData) do
            local matchData = {
                cellType = 0,
                matchType = matchInfo.matchType,
                stageType = matchInfo.stageType,
                isOpen = false,
                globalIdx = globalIdx,
            }
            table.insert(tempOriginData, matchData)
            globalIdx = globalIdx + 1
    
            local matchIdx = #tempOriginData
            for _, condInfo in ipairs(matchInfo.matchReward) do
                local condData = {
                    cellType = 1,
                    conditionType = condInfo.conditionType,
                    startRank = condInfo.startRank,
                    endRank = condInfo.endRank,
                    result = condInfo.result,
                    score = condInfo.score,
                    isOpen = false,
                    parentIdx = matchIdx,
                    globalIdx = globalIdx,
                }
                table.insert(tempOriginData, condData)
                globalIdx = globalIdx + 1
    
                local condIdx = #tempOriginData
                for _, tmpRewardInfo in ipairs(condInfo.rewardArray) do
                    local rewardArr = arrayToLuaTable(GlobalData:call("getCachedRewardData", tmpRewardInfo.rewardID))
                    for _, rewardInfo in ipairs(rewardArr) do
                        local rewardData = {
                            cellType = 2,
                            type = rewardInfo.type,
                            value = rewardInfo.value,
                            isOpen = false,
                            parentIdx = condIdx,
                            globalIdx = globalIdx,
                        }

                        if tmpRewardInfo.rewardCount then
                            rewardData.rewardCount = atoi(tmpRewardInfo.rewardCount)
                        end

                        table.insert(tempOriginData, rewardData)
                        globalIdx = globalIdx + 1
                    end
                end
            end
        end
    end
end

function MatchController:createUIIcon()
    local normalServer = not isCrossServerNow()
    local funOpen = CCCommonUtilsForLua:isFunOpenByKey("wcb_on")
    local resOk = DynamicResourceController2:call("checkDynamicResource", "WorldCraft_face")
    
    if normalServer and funOpen and resOk and FunOpenController:isShow("ui_worldcraft") then
        self:tryCreateIcon()
    end
end

function MatchController:getIconConfig()
	return { iconName = "game.worldCraft.match.UIMatchIcon", iconType = 6, order = 2 }
end

function MatchController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function MatchController:parseData(data, open)
    for k, v in pairs(data) do 
        self[k] = v 
    end

    if open then 
        if DynamicResourceController2:call("checkDynamicResource", "WorldCraft_face") == false then
            DynamicResourceController2:call("bringFront", "WorldCraft_face")
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
            return
        end

        CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
    
        --世界争霸初始化reward
        self:getRewardInfo()

        --娱乐赛
        if data.infoDic.funMode then
            self:openFunViewByData()
        else
            self:openViewByData()
        end 
    end
end

function MatchController:getDataByKey(key)
    return self[key]
end

function MatchController:parseData4Local(data)
    local localData = self:getDataByKey("local")
    if localData then
        for k, v in pairs(data) do 
            localData[k] = v 
        end
    end
end

function MatchController:parseData4Group(data)
    local groupData = self:getDataByKey("group")
    if groupData then
        for k, v in pairs(data) do 
            groupData[k] = v 
        end
    end 
end

function MatchController:parseData4Kncok(data)
    local groupData = self:getDataByKey("knock")
    if groupData then
        for k, v in pairs(data) do 
            groupData[k] = v 
        end
    end 
end

function MatchController:parseData4Fun(data)
    local groupData = self:getDataByKey("fun")
    if groupData then
        for k, v in pairs(data) do 
            groupData[k] = v 
        end
    end 
end

--未进场
function MatchController:notInRoom()
    return atoi(self.room) == RoomEnum.Idle
end

--顶级场
function MatchController:inHighRoom()
    return atoi(self.room) == RoomEnum.High
end

--中级场
function MatchController:inMiddleRoom()
    return atoi(self.room) == RoomEnum.Middle
end

--低级场
function MatchController:inLowRoom()
    return atoi(self.room) == RoomEnum.Low
end

--正规赛
function MatchController:isNormalMatch()
    return atoi(self.roomType) == MatchEnum.Normal
end

--娱乐赛
function MatchController:isFunMatch()
    return atoi(self.roomType) == MatchEnum.Fun
end

--组队期
function MatchController:isOrganizeNow()
    return atoi(self.stage) == StageEnum.Organ
end

--王国赛
function MatchController:isLocalMatchNow()
    return atoi(self.stage) == StageEnum.Local
end

--小组赛
function MatchController:isGroupMatchNow()
    return atoi(self.stage) == StageEnum.Group
end

--淘汰赛
function MatchController:isKnockMatchNow()
    return atoi(self.stage) == StageEnum.Knock
end

--是否有队伍
function MatchController:checkHasTeam()
    return atoi(self.hasTeam) == 1
end

--轮空
function MatchController:isByeNow()
    local bye = self:getDataByKey("bye")
    if bye and bye == "1" then
        return true
    else
        return false
    end
end

--娱乐赛轮空
function MatchController:isFunByeNow()
    local funBye = self:getDataByKey("funBye")
    if funBye and funBye == "1" then
        return true
    else
        return false
    end
end

function MatchController:openViewByData()
    if self:notInRoom() and self:isOrganizeNow() then
        local view = Drequire("game.worldCraft.match.ApplyEntryView"):create()
        PopupViewController:addPopupInView(view)
    else
        if self:isOrganizeNow() then
            if self:checkHasTeam() then
                local view = Drequire("game.worldCraft.match.MyTeamView"):create()
                PopupViewController:addPopupInView(view)
            else
                local view = Drequire("game.worldCraft.match.TeamListView"):create()
                PopupViewController:addPopupInView(view)
            end
        else
            local view = Drequire("game.worldCraft.match.MatchMainView"):create()
            PopupViewController:addPopupInView(view)
        end
    end
end

function MatchController:openFunViewByData()
    if self:notInRoom() then
      local view = Drequire("game.worldCraft.fun.FunApplyEntryView"):create()
        PopupViewController:addPopupInView(view)
    else
        if self:checkHasTeam() then
            local view = Drequire("game.worldCraft.fun.FunMatchMainView"):create(true)
            PopupViewController:addPopupInView(view)
        else
            local view = Drequire("game.worldCraft.fun.FunTeamListView"):create(true)
            PopupViewController:addPopupInView(view)
        end
    end
end

--排行榜
function MatchController:getRankData()
    local title = "45000316"
    local config
    
    if self:isOrganizeNow() then
        if self:inHighRoom() then
            config = {
                name = "craft_high_org",
                id = "35366017",
            }
        elseif self:inMiddleRoom() then
            config = {
                name = "craft_middle_org",
                id = "35366020",
            }
        else
            config = {
                name = "craft_low_org",
                id = "35366023",
            }
        end
    elseif self:isLocalMatchNow() then
        if self:inHighRoom() then
            config = {
                name = "craft_high",
                id = "35366018",
            }
        elseif self:inMiddleRoom() then
            config = {
                name = "craft_middle",
                id = "35366021",
            }
        else
            config = {
                name = "craft_low",
                id = "35366024",
            }
        end
    elseif self:isGroupMatchNow() then
        if self:inHighRoom() then
            config = {
                name = "craft_high",
                id = "35366019",
            }
        elseif self:inMiddleRoom() then
            config = {
                name = "craft_middle",
                id = "35366022",
            }
        else
            config = {
                name = "craft_low",
                id = "35366025",
            }
        end
    end

    return title, config
end

function MatchController:reqBaseData(show, funMode)
    local cmd = InfoCmd:create(show, funMode)
    cmd:send()
end

function MatchController:apply(room, funMode)
    local cmd = ApplyCmd:create(room, funMode)
    cmd:send()
end

function MatchController:reqTeamList(funMode)
    local cmd = TeamListCmd:create(funMode)
    cmd:send()
end

function MatchController:searchTeam(key, funMode)
    local cmd = SearchTeamCmd:create(key, funMode)
    cmd:send()
end

function MatchController:reqMyTeam(funMode)
    local cmd = MyTeamCmd:create(funMode)
    cmd:send()
end

function MatchController:signName(tname, funMode)
    local cmd = SignNameCmd:create(tname, funMode)
    cmd:send()
end

function MatchController:reqTeamRecord()
    local cmd = TeamRecordCmd:create()
    cmd:send()
end

function MatchController:createTeam(funMode, timeIndex)
    local cmd = CreateTeamCmd:create(funMode, timeIndex)
    cmd:send()
end

function MatchController:applyTeam(uuid, funMode)
    local cmd = ApplyTeamCmd:create(uuid, funMode)
    cmd:send()
end

function MatchController:cancelApply(uuid, funMode)
    local cmd = CancelApplyCmd:create(uuid, funMode)
    cmd:send()
end

function MatchController:expireMember(uid, funMode)
    local cmd = ExpireMemberCmd:create(uid, funMode)
    cmd:send()
end

function MatchController:dismissTeam(funMode)
    local cmd = DismissTeamCmd:create(funMode)
    cmd:send()
end

function MatchController:leaveTeam(funMode)
    local cmd = LeaveTeamCmd:create(funMode)
    cmd:send()
end

function MatchController:reqApplyList(funMode)
    local cmd = CheckApplyCmd:create(funMode)
    cmd:send()
end

function MatchController:agreeApply(uuid, funMode)
    local cmd = AgreeApplyCmd:create(uuid, funMode)
    cmd:send()
end

function MatchController:refuseApply(uuid, all, funMode)
    local cmd = RefuseApplyCmd:create(uuid, all, funMode)
    cmd:send()
end

function MatchController:chooseTime(zone)
    local cmd = ChooseTimeCmd:create(zone)
    cmd:send()
end

function MatchController:chooseZone(zone)
    local cmd = ChooseZoneCmd:create(zone)
    cmd:send()
end

function MatchController:funApply(apply)
    local cmd = FunApplyCmd:create(apply)
    cmd:send()
end

function MatchController:match()
    local cmd = MatchCmd:create()
    cmd:send()
end

----排行榜----
function MatchController:reqRankData(room)
    local cmd = RankDataCmd:create(room)
    cmd:send()
end

function MatchController:reqTeamMember(teamUid, global)
    local cmd = TeamMemberCmd:create(teamUid, global)
    cmd:send()
end
----排行榜----

----分配奖励----
function MatchController:reqPresentData()
    local cmd = PresentDataCmd:create()
    cmd:send()
end

function MatchController:dispatchPresent(presentId, uid)
    local cmd = DispatchCmd:create(presentId, uid)
    cmd:send()
end

function MatchController:reqDispatchRecord()
    local cmd = DispatchRecordCmd:create()
    cmd:send()
end
----分配奖励----

function MatchController:showRule()
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_rule")

    local view = Drequire("game.worldCraft.match.RuleView").new()
    PopupViewController:addPopupView(view)
end

function MatchController:showOverView()
    if DynamicResourceController2:call("checkDynamicResource", "WorldCraft_face") == false then
        DynamicResourceController2:call("bringFront", "WorldCraft_face")
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
        return
    end

    --世界争霸初始化reward
    self:getRewardInfo()

    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")

    local view = Drequire("game.worldCraft.match.MatchOverView").new()
    PopupViewController:addPopupInView(view)
end

function MatchController:purge()
    s_MatchInstance = nil
    self.m_preRankData = nil
end

-- 世界榜
function MatchController:setPreRankData(tbl)
    if tbl.rank then
        for k, v in ipairs (tbl.rank) do
            v.showType = 2 -- 世界榜信息 cell
            self.m_preRankData[v.uid] = v
        end
    end
end

function MatchController:getRankTabData(type, view)
    local tabData = {}
    for k, v in pairs (self.m_preRankData or {}) do
        v.view = view
        if type == 0 then -- 总榜
            table.insert( tabData, #tabData + 1, v)
        elseif type == 1 then -- 前128名
            if atoi(v.rank) <= self.allPlayerNum then
                table.insert( tabData, #tabData + 1, v)
            end
        else -- 128名之后
            if atoi(v.rank) > self.allPlayerNum then
                table.insert( tabData, #tabData + 1, v)
            end
        end
    end
    table.sort( tabData, function(a, b) return atoi(a.rank) < atoi(b.rank) end )
    return tabData
end

function MatchController:resetRankData()
    self.m_preRankData = {}
end

function MatchController:setSelfRankData(tbl)
    if tbl.selfrank and tbl.selfrank.rank then
        self.selfRank = atoi(tbl.selfrank.rank)
    end
end

function MatchController:getRankRefreshTime()
    local k12 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k12")) or 0
    return k12
end

function MatchController:getTotalPlayerNum()
    local k13 = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k13"))
    if k13 <= 0 then
        k13 = 128
    end
    return k13
end

return MatchController