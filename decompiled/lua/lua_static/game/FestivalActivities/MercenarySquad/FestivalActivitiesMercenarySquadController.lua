-- 佣兵小队控制类，包含服务器协议与数据逻辑
local FestivalActivitiesMercenarySquadController = class("FestivalActivitiesMercenarySquadController")
local _FestivalActivitiesMercenarySquadController_ = _FestivalActivitiesMercenarySquadController_ or nil

local MercenarySquadCMD = {
    allianceList = "sworn.allianceList",
    unionTask = "sworn.unionTask",
    unionReward = "sworn.unionReward",
    linkTask = "sworn.linkTask",
    linkHis = "sworn.linkHis",
    linkRefresh = "sworn.linkRefresh",
    msInfo = "sworn.info",
    msRemind = "sworn.remind",
    msSearch = "sworn.search",
}

-----------------------1.联盟好友列表-----------------------------
local MercenarySquadAllianceListCommand = class("MercenarySquadAllianceListCommand", LuaCommandBase)
function MercenarySquadAllianceListCommand:create(params)
    local ret = MercenarySquadAllianceListCommand.new()
    ret:initWithName(MercenarySquadCMD.allianceList)
    return ret
end

function MercenarySquadAllianceListCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgMercenarySquadAllianceListCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------2.团队任务面板-----------------------------
local MercenarySquadUnionTaskCommand = class("MercenarySquadUnionTaskCommand", LuaCommandBase)
function MercenarySquadUnionTaskCommand:create(params)
    local ret = MercenarySquadUnionTaskCommand.new()
    ret:initWithName(MercenarySquadCMD.unionTask)
    return ret
end

function MercenarySquadUnionTaskCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgMercenarySquadUnionTaskCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------3.团队任务领奖-----------------------------
local MercenarySquadUnionRewardCommand = class("MercenarySquadUnionRewardCommand", LuaCommandBase)
function MercenarySquadUnionRewardCommand:create(params)
    local ret = MercenarySquadUnionRewardCommand.new()
    ret:initWithName(MercenarySquadCMD.unionReward)
    ret:putParam("taskId", CCInteger:create(atoi(params.taskId)))
    ret:putParam("phase", CCInteger:create(atoi(params.phase)))
    return ret
end

function MercenarySquadUnionRewardCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    createTableFlyReward(tbl.reward)
    CCSafeNotificationCenter:postNotification("MsgMercenarySquadUnionRewardCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------4.接力面板-----------------------------
local MercenarySquadLinkTaskCommand = class("MercenarySquadLinkTaskCommand", LuaCommandBase)
function MercenarySquadLinkTaskCommand:create(params)
    local ret = MercenarySquadLinkTaskCommand.new()
    ret:initWithName(MercenarySquadCMD.linkTask)
    return ret
end

function MercenarySquadLinkTaskCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgMercenarySquadLinkTaskCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------5.接力历史-----------------------------
local MercenarySquadLinkHisCommand = class("MercenarySquadLinkHisCommand", LuaCommandBase)
function MercenarySquadLinkHisCommand:create(params)
    local ret = MercenarySquadLinkHisCommand.new()
    ret:initWithName(MercenarySquadCMD.linkHis)
    return ret
end

function MercenarySquadLinkHisCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgMercenarySquadLinkHisCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------6.刷新接力-----------------------------
local MercenarySquadLinkRefreshCommand = class("MercenarySquadLinkRefreshCommand", LuaCommandBase)
function MercenarySquadLinkRefreshCommand:create(params)
    local ret = MercenarySquadLinkRefreshCommand.new()
    ret:initWithName(MercenarySquadCMD.linkRefresh)
    return ret
end

function MercenarySquadLinkRefreshCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgMercenarySquadLinkRefreshCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------7.活动信息-----------------------------
local MercenarySquadInfoCommand = class("MercenarySquadInfoCommand", LuaCommandBase)
function MercenarySquadInfoCommand:create(params)
    local ret = MercenarySquadInfoCommand.new()
    ret:initWithName(MercenarySquadCMD.msInfo)
    return ret
end

function MercenarySquadInfoCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgMercenarySquadInfoCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------8.邮件提醒-----------------------------
local MercenarySquadRemindCommand = class("MercenarySquadRemindCommand", LuaCommandBase)
function MercenarySquadRemindCommand:create(params)
    local ret = MercenarySquadRemindCommand.new()
    ret:initWithName(MercenarySquadCMD.msRemind)
    return ret
end

function MercenarySquadRemindCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgMercenarySquadRemindCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------9.搜索玩家列表-----------------------------
local MercenarySquadSearchCommand = class("MercenarySquadSearchCommand", LuaCommandBase)
function MercenarySquadSearchCommand:create(params)
    local ret = MercenarySquadSearchCommand.new()
    ret:initWithName(MercenarySquadCMD.msSearch)
    ret:putParam("name", CCString:create(params.name))
    ret:putParam("page", CCInteger:create(atoi(params.page)))
    return ret
end

function MercenarySquadSearchCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgMercenarySquadSearchCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------------------------------------------------
function FestivalActivitiesMercenarySquadController.getInstance()
    if not _FestivalActivitiesMercenarySquadController_ then
        _FestivalActivitiesMercenarySquadController_ = FestivalActivitiesMercenarySquadController.new()
    end
    return _FestivalActivitiesMercenarySquadController_
end

function FestivalActivitiesMercenarySquadController:ctor()
    self.commonTeamCtrl = require("game.controller.CommonTeamController").getInstance()
    self.taskOpen = 0
    self.allTeamInfo = {}
    self.myTeamInfo = {} 
    self.myInvitedTeamInfo = {} -- 邀请我的队伍列表
    self.hasTeam = false
    self.isLeader = false
    self.myTeamUUID = ""
    self.unionTaskData = {}
    self.theRegistTime = 0
    self.theSwornTime = 0
end

function FestivalActivitiesMercenarySquadController:purge()
    
end

function FestivalActivitiesMercenarySquadController:getCmdMsgStr(cmdType)
    return MercenarySquadCMD[cmdType]
end

function FestivalActivitiesMercenarySquadController:requestData(type, params)
    local MercenarySquadCMDFile = {
        allianceList = MercenarySquadAllianceListCommand,
        unionTask = MercenarySquadUnionTaskCommand,
        unionReward = MercenarySquadUnionRewardCommand,
        linkTask = MercenarySquadLinkTaskCommand,
        linkHis = MercenarySquadLinkHisCommand,
        linkRefresh = MercenarySquadLinkRefreshCommand,
        msInfo = MercenarySquadInfoCommand,
        msRemind = MercenarySquadRemindCommand,
        msSearch = MercenarySquadSearchCommand,
    }
    if self.commonTeamCtrl:getCmdMsgStr(type) ~= "" then
        self.commonTeamCtrl:requestData(type, params)
    else
        local reqCmd = MercenarySquadCMDFile[type]:create(params)
        if reqCmd ~= nil then
            reqCmd:send()
        end
    end
end

function FestivalActivitiesMercenarySquadController:setTaskOpen(taskOpen)
    self.taskOpen = tonumber(taskOpen) or 0
end

function FestivalActivitiesMercenarySquadController:setAllTeamInfo(tbl)
    self.allTeamInfo = {}
    if tbl.t_arrays then 
        for i=1, #tbl.t_arrays do
            local perData = tbl.t_arrays[i]
            perData.pic = tbl.t_arrays[i].icon
            perData.name = tbl.t_arrays[i].leader
            perData.cellType = 1
            table.insert(self.allTeamInfo, #self.allTeamInfo+1, perData)
        end
    end
    
    self:setMyTeamInfo(tbl)
end

function FestivalActivitiesMercenarySquadController:setMyTeamInfo(tbl)
    self:dismissTeam()
    if tbl.crossteam then
        self.hasTeam = true
        self.myTeamInfo = tbl.crossteam.members or {}
        local t_leader = tbl.t_leader
        local tuuid = tbl.crossteam.tuuid
        self.myTeamUUID = tuuid
        if t_leader == utils.getSelfUid() then
            self.isLeader = true
        end
        for i=1, #self.myTeamInfo do
            self.myTeamInfo[i].tuuid = tuuid
            if self.myTeamInfo[i].uid == t_leader then
                self.myTeamInfo[i].isLeader = 1 
            else
                self.myTeamInfo[i].isLeader = 0
            end
        end
        table.sort(self.myTeamInfo, function (a, b) return a.isLeader > b.isLeader end)
    end
end

function FestivalActivitiesMercenarySquadController:setMyInvitedTeamInfo(tbl)
    self.myInvitedTeamInfo = {}
    if tbl.t_invite then
        for i=1, #tbl.t_invite do
            local perData = tbl.t_invite[i]
            perData.pic = tbl.t_invite[i].icon
            perData.name = tbl.t_invite[i].leader
            perData.cellType = 1
            table.insert(self.myInvitedTeamInfo, #self.myInvitedTeamInfo+1, perData)
        end
    end
end

function FestivalActivitiesMercenarySquadController:getTeamMemMaxNum()
    local k1 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sworn", "k1")) or 5
    return k1
end

function FestivalActivitiesMercenarySquadController:getTaskActTeamMemNum()
    local k2 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sworn", "k2")) or 5
    return k2
end

function FestivalActivitiesMercenarySquadController:getNewPlayerBuffNum()
    local k3 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sworn", "k3")) or 0
    return k3
end

function FestivalActivitiesMercenarySquadController:getBackPlayerBuffNum()
    local k4 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sworn", "k4")) or 0
    return k4
end

function FestivalActivitiesMercenarySquadController:getRefreshGoldNum()
    local k5 = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "sworn", "k5")) or 500
    return k5
end

function FestivalActivitiesMercenarySquadController:getOriginServer()
    local crossServerId = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
	local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
	local originServer = 0
	if crossServerId > 0 then 
		originServer = crossServerId 
	else
		originServer = selfServerId
    end
    return originServer
end

function FestivalActivitiesMercenarySquadController:getLinkTaskInfoById(id)
    local data = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("sworn_link_task")
    if xmlData then
        for k,v in pairs(xmlData) do
            if v.id == id then
                data = v
            end
        end
    end
    return data
end

function FestivalActivitiesMercenarySquadController:getBountyTaskInfoById()
    self.unionTaskData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("sworn_union_task")
    if xmlData then
        for k, v in pairs(xmlData) do
            table.insert(self.unionTaskData, #self.unionTaskData+1, v)
        end
        table.sort(self.unionTaskData, function (a, b)
            return atoi(a.id) < atoi(b.id)
        end)
    end
end

function FestivalActivitiesMercenarySquadController:judgePlayerType(registTime, swornTime)
    local playerType = 0  -- 普通玩家
    if atoi(registTime) > self.theRegistTime and self.theRegistTime > 0 then 
        playerType = 1  -- 新玩家
    else
        if atoi(swornTime) > self.theSwornTime and self.theSwornTime > 0 then
            playerType = 2  -- 回归玩家
        end
    end
    return playerType
end

function FestivalActivitiesMercenarySquadController:getTaskPointReward()
    local scoreData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("sworn_link_reward")
    if xmlData then
        for k,v in pairs(xmlData) do
            local oneData = v
            local scoreArr = string.split(v.task_point, "-")
            oneData.min = tonumber(scoreArr[1])
            oneData.max = tonumber(scoreArr[2])
            table.insert( scoreData, #scoreData + 1, oneData )
        end
    end
    table.sort( scoreData, function(a, b) return tonumber(a.id) < tonumber(b.id) end )
    return scoreData
end

function FestivalActivitiesMercenarySquadController:openTaskPointRewardView(point)
    local scoreData = self:getTaskPointReward()
	local function doRefresh()
		local found = false
		local index = 0
		local rewardTab = {}
		for i = 1, #(scoreData or {}) do
			local left = atoi(scoreData[i].min)
			local right = atoi(scoreData[i].max)
			if not found then
				if left <= point and point <= right then
					found = true
					index = #rewardTab
				end
			end

			local titleStr = ""
			if left < right then
                titleStr = getLang("170920", tostring(left) .. "-" .. tostring(right))
			else
				titleStr = getLang("170920", tostring(left))
			end
			rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
			local rwd = GlobalData:call("getCachedRewardData", scoreData[i].per_reward)
			local rwdData = arrayToLuaTable(rwd)
			for _, v in pairs(rwdData) do
				rewardTab[#rewardTab + 1] = v
			end
        end
        local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, index, getLang("623028"), getLang("42804544")) 
        PopupViewController:call("addPopupView", view)
	end

	local rewards = {}
	for i = 1, #(scoreData or {})do
		rewards[#rewards+1] = scoreData[i].per_reward
	end

	XEvtTimer:getMultiReward(rewards, function()
        for i = 1, #rewards do
        	XEvtTimer:getRewardById(rewards[i], function()
        	end)
        end

        doRefresh()
	end)
end

function FestivalActivitiesMercenarySquadController:dismissTeam()
    self.myTeamInfo = {}
    self.hasTeam = false
    self.isLeader = false
    self.myTeamUUID = ""
end

return FestivalActivitiesMercenarySquadController
