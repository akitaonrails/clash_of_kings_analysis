-- 巨龙S11控制类，包括协议和数据处理
local DragonBattleS11Controller = class("DragonBattleS11Controller")
local _DragonBattleS11Controller_ = _DragonBattleS11Controller_ or nil

-------------------------------------------------------------------
local dbEnterCmdStr = "dragon.battle.enter"
local DragonBattleEnterCommand = class("DragonBattleEnterCommand", LuaCommandBase)
function DragonBattleEnterCommand:create(callBack)
    local ret = DragonBattleEnterCommand.new()
    ret:initWithName(dbEnterCmdStr)
    ret.callBack = callBack
    return ret
end

function DragonBattleEnterCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= dbEnterCmdStr then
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
    if tbl == nil or tbl.serverInfo == nil then 
		Dprint("DragonBattleEnterCommand dragon battle no server Info");
		return 
	end
    -- dump(infoTable,"hxq enterDragonBattleWorld infoTable is ")
	-- if infoTable == nil then return end
	-- if infoTable.serverInfo == nil then return end

    if self.callBack then
        self.callBack(params)
    end
    LogController:postEventLog("DragonBattle_Enter_1")
    SceneController:call("setChangeSceneType", BattleChangeType.Dragon)
    GameController:call("crossServerHandler", params, true)

    return true
end

-------------------------------------------------------------------
local dbLeaveCmdStr = "dragon.battle.leave"
local DragonBattleLeaveCommand = class("DragonBattleLeaveCommand", LuaCommandBase)
function DragonBattleLeaveCommand:create(callBack)
    local ret = DragonBattleLeaveCommand.new()
    ret:initWithName(dbLeaveCmdStr)
    ret.callBack = callBack
    return ret
end

function DragonBattleLeaveCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= dbLeaveCmdStr then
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

    if self.callBack then
        self.callBack(params)
    end
    LogController:postEventLog("DragonBattle_Leave_1")
    SceneController:call("setChangeSceneType", BattleChangeType.OwnServer)
    GameController:call("crossServerHandler", params, true)
    return true
end

-------------------------------------------------------------------
local dbInfoCmdStr = "dragon.battle.info"
local DragonBattleInfoCommand = class("DragonBattleInfoCommand", LuaCommandBase)
function DragonBattleInfoCommand:create(callBack)
    local ret = DragonBattleInfoCommand.new()
    ret:initWithName(dbInfoCmdStr)
    ret.callBack = callBack
    return ret
end

function DragonBattleInfoCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= dbInfoCmdStr then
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

    if self.callBack then
        self.callBack(params)
    end
    CCSafeNotificationCenter:postNotification("MsgDragonBattleInfoBack", params)
    ActivityController.getInstance():call("parssDragonData", params)
    CCSafeNotificationCenter:postNotification("activity_cell_refresh") 
    CCSafeNotificationCenter:postNotification("MsgDragonBattleUpdateRed", params)
    return true
end

-------------------------------------------------------------------
local dbGetSeasonRewardCmdStr = "dragon.battle.get.season.reward"
local DragonBattleSeasonRewardCommand = class("DragonBattleSeasonRewardCommand", LuaCommandBase)
function DragonBattleSeasonRewardCommand:create(callBack)
    local ret = DragonBattleSeasonRewardCommand.new()
    ret:initWithName(dbGetSeasonRewardCmdStr)
    ret.callBack = callBack
    return ret
end

function DragonBattleSeasonRewardCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= dbGetSeasonRewardCmdStr then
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

    if self.callBack then
        self.callBack(params)
    end
    return true
end

-------------------------------------------------------------------
local dbAutoApplyCmdStr = "dragonBattle.autoApply"
local DragonBattleAutoSignCommand = class("DragonBattleAutoSignCommand", LuaCommandBase)
function DragonBattleAutoSignCommand:create(state,callBack)
    local ret = DragonBattleAutoSignCommand.new()
    ret:initWithName(dbAutoApplyCmdStr)
    ret:putParam("state", CCInteger:create(state))
    ret.callBack = callBack
    return ret
end

function DragonBattleAutoSignCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= dbAutoApplyCmdStr then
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

    if self.callBack then
        self.callBack(params)
    end
    return true
end

-------------------------------------------------------------------
local dbFightRankCmdStr = "dragon.battle.fight.rank" -- 小黄书
local DragonBattleFightRankCommand = class("DragonBattleFightRankCommand", LuaCommandBase)
function DragonBattleFightRankCommand:create()
    local ret = DragonBattleFightRankCommand.new()
    ret:initWithName(dbFightRankCmdStr)
    return ret
end

function DragonBattleFightRankCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", tbl.errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
		end
        return true
    end

    CCSafeNotificationCenter:postNotification("MsgDragonBattleFightRankBack", params)
    return true
end

-------------------------------------------------------------------
local DragonBattleNextMatchCommand = class("DragonBattleNextMatchCommand", LuaCommandBase)
function DragonBattleNextMatchCommand:create(onlyOwner)
    local ret = DragonBattleNextMatchCommand.new()
    if onlyOwner then
        ret:putParam("onlyOwner", CCInteger:create(onlyOwner))
    end
    ret:initWithName("dragonBattle8.nextMatch")
    return ret
end

function DragonBattleNextMatchCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", tbl.errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
		end
        return true
    end
    CCSafeNotificationCenter:postNotification("MsgDragonBattleNextMatchBack", params)
    return true
end

-------------------------------------------------------------------
local DragonBattleFinalMatchCommand = class("DragonBattleFinalMatchCommand", LuaCommandBase)
function DragonBattleFinalMatchCommand:create(onlyOwner, callBack)
    local ret = DragonBattleFinalMatchCommand.new()
    ret:initWithName("dragonBattle8.finalMatch")
    ret.callBack = callBack
    return ret
end

function DragonBattleFinalMatchCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", tbl.errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
		end
        return true
    end
    CCSafeNotificationCenter:postNotification("MsgDragonBattleFinalMatchBack", params)
    return true
end

-------------------------------------------------------------------
local DragonBattleAllFightDetailCommand = class("DragonBattleAllFightDetailCommand", LuaCommandBase)
function DragonBattleAllFightDetailCommand:create()
    local ret = DragonBattleAllFightDetailCommand.new()
    ret:initWithName("dragonBattle8.allFightDetail")
    return ret
end

function DragonBattleAllFightDetailCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", tbl.errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
		end
        return true
    end
    CCSafeNotificationCenter:postNotification("MsgDragonBattleAllFightDetailBack", params)
    return true
end

-------------------------------------------------------------------
local DragonBattleHistoryInfoCommand = class("DragonBattleHistoryInfoCommand", LuaCommandBase)
function DragonBattleHistoryInfoCommand:create(infoType, winTeamId)
    local ret = DragonBattleHistoryInfoCommand.new()
    ret:putParam("type", CCInteger:create(infoType))
    ret:putParam("winTeamId", CCString:create(winTeamId))
    ret:initWithName("dragonBattle8.historyInfo")
    return ret
end

function DragonBattleHistoryInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", tbl.errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
		end
        return true
    end
    CCSafeNotificationCenter:postNotification("MsgDragonBattleHistoryInfoBack", params)
    return true
end

-------------------------------------------------------------------
local DragonBattleAllianceInfoCommand = class("DragonBattleAllianceInfoCommand", LuaCommandBase)
function DragonBattleAllianceInfoCommand:create(allianceId, sid)
    local ret = DragonBattleAllianceInfoCommand.new()
    ret:putParam("sid", CCInteger:create(sid))
    ret:putParam("allianceId", CCString:create(allianceId))
    ret:initWithName("dragonBattle8.allianceInfo")
    return ret
end

function DragonBattleAllianceInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", tbl.errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
		end
        return true
    end
    CCSafeNotificationCenter:postNotification("MsgDragonBattleAllianceInfoBack", params)
    return true
end

-------------------------------------------------------------------
local DragonBattleGroupRankCommand = class("DragonBattleGroupRankCommand", LuaCommandBase)
function DragonBattleGroupRankCommand:create()
    local ret = DragonBattleGroupRankCommand.new()
    ret:initWithName("dragonBattleS12.groupRank")
    return ret
end

function DragonBattleGroupRankCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", tbl.errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
		end
        return true
    end
    CCSafeNotificationCenter:postNotification("MsgDragonBattleGroupRankBack", params)
    return true
end

-------------------------------------------------------------------
local DragonBattleAdditionDetailCommand = class("DragonBattleAdditionDetailCommand", LuaCommandBase)
function DragonBattleAdditionDetailCommand:create()
    local ret = DragonBattleAdditionDetailCommand.new()
    ret:initWithName("dragonBattleS12.additionDetail")
    return ret
end

function DragonBattleAdditionDetailCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", tbl.errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
		end
        return true
    end
    CCSafeNotificationCenter:postNotification("MsgDragonBattleAdditionDetailBack", params)
    return true
end

-------------------------------------------------------------------
local DragonBattleTeamPlayerRankCommand = class("DragonBattleTeamPlayerRankCommand", LuaCommandBase)
function DragonBattleTeamPlayerRankCommand:create()
    local ret = DragonBattleTeamPlayerRankCommand.new()
    ret:initWithName("dragonBattleS12.teamPlayerRank")
    return ret
end

function DragonBattleTeamPlayerRankCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", tbl.errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
		end
        return true
    end
    CCSafeNotificationCenter:postNotification("MsgDragonBattleTeamPlayerRankBack", params)
    return true
end

-------------------------------------------------------------------
local dbComfirmCmdStr = "dragon.battle.comfirm.reward"
local DragonComfirmCommand = class("DragonComfirmCommand", LuaCommandBase)
function DragonComfirmCommand:create()
    local ret = DragonComfirmCommand.new()
    ret:initWithName(dbComfirmCmdStr)
    return ret
end

function DragonComfirmCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    GameController:call("removeWaitInterface")
    CCSafeNotificationCenter:postNotification("MSG_DRAGON_COMFIRMREWARDBACK", params)
    return true
end

-------------------------------------------------------------------
local dbGetRewardCmdStr = "dragon.battle.get.reward"
local DragonGetCommand = class("DragonGetCommand", LuaCommandBase)
function DragonGetCommand:create()
    local ret = DragonGetCommand.new()
    ret:initWithName(dbGetRewardCmdStr)
    return ret
end

function DragonGetCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    GameController:call("removeWaitInterface")
    CCSafeNotificationCenter:postNotification("MSG_DRAGON_GETREWARDBACK", params)
    return true
end

-------------------------------------------------------------------
DragonBattleS11Controller.CampType = {-- -1中立, 0红, 1蓝 
    NONE = "-1",        --没有选择任何阵营
    RED  = "0",         --阵营红 
    BLUE = "1",         --阵营蓝 
}
DragonBattleS11Controller.DragonBattleScheduleState = {
    warmUp 			= 1,-- 预热
    dragon_rank 	= 2,-- 巨龙榜
    champion_group 	= 3,-- 冠军组小组赛
	champion_area 	= 4,-- 冠军组淘汰赛
	champion_final 	= 5,-- 冠军组决赛
    data_rank		= 6,-- 数据榜
}

function DragonBattleS11Controller.getInstance()
    if not _DragonBattleS11Controller_ then
        _DragonBattleS11Controller_ = DragonBattleS11Controller.new()
    end
    return _DragonBattleS11Controller_
end

function DragonBattleS11Controller:ctor()
    self.s11RedPointMap = {}
    self.m_applyTimeIdx = -1
    self.battleInfo = nil
    self.scheduleSelectedIdx = -1
end

function DragonBattleS11Controller:purge()
end

function DragonBattleS11Controller:reqDragonBattleEnter(callBack)
    local cmd = DragonBattleEnterCommand:create(callBack)
    cmd:send()
    GameController:call("showWaitInterface")
end

function DragonBattleS11Controller:reqDragonBattleLeave(callBack)
    local cmd = DragonBattleLeaveCommand:create(callBack)
    cmd:send()
    GameController:call("showWaitInterface")
end

function DragonBattleS11Controller:reqGetDragonBattleInfo(callBack)
    local function cbFunc(dict)
        if callBack then callBack(dict) end
        local tbl = dictToLuaTable(dict)  
        self:setBattleInfo(tbl)
    end
    local cmd = DragonBattleInfoCommand:create(cbFunc)
    cmd:send()
    GameController:call("showWaitInterface")
end

function DragonBattleS11Controller:reqGetSeasonReward(callBack)
    local cmd = DragonBattleSeasonRewardCommand:create(callBack)
    cmd:send()
    GameController:call("showWaitInterface")
end

function DragonBattleS11Controller:reqAutoApply(state, callBack)
    local cmd = DragonBattleAutoSignCommand:create(state, callBack)
    cmd:send()
    GameController:call("showWaitInterface")
end

function DragonBattleS11Controller:reqDragonBattleFightRank(callBack)
    local cmd = DragonBattleFightRankCommand:create(callBack)
    cmd:send()
    GameController:call("showWaitInterface")
end

function DragonBattleS11Controller:reqNextMatch(onlyOwner)
    local cmd = DragonBattleNextMatchCommand:create(onlyOwner)
    cmd:send()
end

function DragonBattleS11Controller:reqFinalMatch()
    local cmd = DragonBattleFinalMatchCommand:create()
    cmd:send()
end

--对战列表
function DragonBattleS11Controller:reqAllFightDetail(callBack)
    local cmd = DragonBattleAllFightDetailCommand:create(callBack)
    cmd:send()
    GameController:call("showWaitInterface")
end

--巨龙赛程回看历史信息
function DragonBattleS11Controller:reqHistoryInfo(infoType, winTeamId)
    local cmd = DragonBattleHistoryInfoCommand:create(infoType, winTeamId)
    cmd:send()
    GameController:call("showWaitInterface")
end

--联盟数据带巨龙信息
function DragonBattleS11Controller:reqAllianceInfo(allianceId, sid)
    local cmd = DragonBattleAllianceInfoCommand:create(allianceId, sid)
    cmd:send()
    GameController:call("showWaitInterface")
end

function DragonBattleS11Controller:reqDragonComfirmReward()
    local cmd = DragonComfirmCommand:create()
    cmd:send()
end

function DragonBattleS11Controller:reqDragonGetCommand()
    local cmd = DragonGetCommand:create()
    cmd:send()
end

--报名时段idx
function DragonBattleS11Controller:getApplyTimeIdx()
    return self.m_applyTimeIdx
end

function DragonBattleS11Controller:setApplyTimeIdx(idx)
    self.m_applyTimeIdx = idx
end

function DragonBattleS11Controller:getScheduleSelectedIdx()
    return self.scheduleSelectedIdx
end

function DragonBattleS11Controller:setScheduleSelectedIdx(idx)
    self.scheduleSelectedIdx = idx
end

function DragonBattleS11Controller:getBattleInfo()
    return self.battleInfo
end

function DragonBattleS11Controller:setBattleInfo(info)
    self.battleInfo = info
end

local WarmUpActId = "57696"
function DragonBattleS11Controller:getWarmUpActId()
    return WarmUpActId
end

function DragonBattleS11Controller:getScheduleCfg()
    if not self.scheduleXmlData then
        self.scheduleXmlData = luaXmlController:getGroupByKey("luaxml_S11_dc_schedule")
    end
    if not self.scheduleData then 
        self.scheduleData = {}
        for k, v in pairs(self.scheduleXmlData) do
            table.insert(self.scheduleData, v)
        end
        table.sort( self.scheduleData, function ( a,b )
            return tonumber(a.id) < tonumber(b.id)
        end )
    end

    return self.scheduleData or {}
end

function DragonBattleS11Controller:operationAuthority(minRank)
    if not minRank then minRank = 5 end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local rank = allianceInfo:getProperty("rank")
    local authority = rank >= minRank
    return authority
end

------------------------------ 巨龙红点 start------------------------------
function DragonBattleS11Controller:updateBattleInfoRed(tbl) 
    local s11RedPointMap = {}
    local ymd = CCCommonUtilsForLua:call("timeStampToYMD", getWorldTime())
    local userEmployeeData = tbl.userEmployeeData
    local employeeCanJoin = AllianceManager:call("getInstance"):call("getEmployeeCanJoin")
    local employeeRedToday = ymd ~= CCUserDefault:sharedUserDefault():getStringForKey("db_userEmployee")
    s11RedPointMap["db_userEmployee"] = (not table.isNilOrEmpty(userEmployeeData) and employeeCanJoin and employeeRedToday) and 1 or 0
  
    if not tbl.state then return end
    local dragonBattleState = atoi(tbl.state) or 0
    local dragonTeamApplyState = atoi(tbl.teamApplyState) or 0
    
    local redPotKeyStr = "m_s11RedPotSpr_"..dragonBattleState
    local clickDayCache = ymd ~= CCUserDefault:sharedUserDefault():getStringForKey(redPotKeyStr) -- 当日首次点
    local canFight = atoi(tbl.canFight) or 0 
    if (dragonBattleState==DragonBattleState.apply ) then
        s11RedPointMap[redPotKeyStr] = (clickDayCache and dragonTeamApplyState==0) and 1 or 0
    elseif (dragonBattleState==DragonBattleState.prepare or dragonBattleState==DragonBattleState.fight) and dragonTeamApplyState==1 then 
        clickDayCache = ymd ~= CCUserDefault:sharedUserDefault():getStringForKey("m_s11RedPotSpr_dbJoin") 
        if dragonBattleState==DragonBattleState.prepare then  --战场开启倒计时 进入
            local fightBeginTime = ActivityController.getInstance():getProperty("fightBeginTime") 
            local left = fightBeginTime - getWorldTime()
            local redState = clickDayCache and canFight and ((fightBeginTime and fightBeginTime >= 0) and left<=0 and not dragonBattleState>=DragonBattleState.rank_apply)
            s11RedPointMap["m_s11RedPotSpr_dbJoin"] = redState and 1 or 0
        else
            -- 战场剩余时间 进入战场
            s11RedPointMap["m_s11RedPotSpr_dbJoin"] = (clickDayCache and canFight) and 1 or 0
        end
    elseif (dragonBattleState==DragonBattleState.rank_apply or dragonBattleState==DragonBattleState.rank_cal) then
        local m_isS8Apply = atoi(tbl.rankApplyState)
        local clickCache = not CCUserDefault:sharedUserDefault():getBoolForKey("m_s11RedPotSpr_dbRank", false) 
        clickCache = clickCache and self:getScheduleSelectedIdx() == DragonBattleS11Controller.DragonBattleScheduleState.dragon_rank
        if self:operationAuthority() then
            s11RedPointMap["m_s11RedPotSpr_dbRank"] = (clickCache and (dragonBattleState==DragonBattleState.rank_apply and m_isS8Apply == 0)) and 1 or 0
        else
            s11RedPointMap["m_s11RedPotSpr_dbRank"] = clickCache and 1 or 0
        end
    elseif dragonBattleState==DragonBattleState.champion_choose_group then -- 选择分组
		s11RedPointMap[redPotKeyStr] = (clickDayCache) and 1 or 0
    elseif (dragonBattleState==DragonBattleState.champion_draw) then --抽签阶段
        local s8DrawNum = atoi(tbl.sign) or 0
        local rankNum = atoi(tbl.rank) or 0
        s11RedPointMap[redPotKeyStr] = (clickDayCache and s8DrawNum <=0 and rankNum <=0) and 1 or 0
    elseif (dragonBattleState==DragonBattleState.champion_area or dragonBattleState==DragonBattleState.champion_final) then -- 进入
        local innerState = atoi(tbl.innerstate) or 0
        local kStr = string.format("%s_%d",redPotKeyStr, innerState)
        if not s11RedPointMap[kStr] then 
            s11RedPointMap[kStr] = {}
        end
        local subKeyStr = innerState==8 and "selectTime" or "enterBattle"
        clickDayCache = ymd ~= CCUserDefault:sharedUserDefault():getStringForKey(string.format("%s_%s",kStr, subKeyStr))
        if innerState == 8 and dragonBattleState==DragonBattleState.champion_area then
            s11RedPointMap[kStr][subKeyStr] = (string.isNilOrEmpty(tbl.chooseTime) and clickDayCache) and 1 or 0
        elseif innerState == 10 then
            s11RedPointMap[kStr][subKeyStr] = (innerState == 10 and clickDayCache) and 1 or 0
        end
    elseif dragonBattleState==DragonBattleState.hour_apply then -- 选择时间
        -- local subKeyStr = "selectTime"
        -- clickDayCache = ymd ~= CCUserDefault:sharedUserDefault():getStringForKey(string.format("%s_%s", redPotKeyStr, subKeyStr))
        s11RedPointMap[redPotKeyStr] = (string.isNilOrEmpty(tbl.chooseTime) and tbl.chooseTime ~= "" and clickDayCache) and 1 or 0
    end
    self.s11RedPointMap = s11RedPointMap
end

function DragonBattleS11Controller:checkTotalRedPointCount()
    -- dump(self.s11RedPointMap, 'self.s11RedPointMap:')
    if not self.s11RedPointMap then return 0 end
    local total = 0
    for key, value in pairs(self.s11RedPointMap) do
        local count = self:getRedPointCount(key)
        total = total + count 
    end
    return total
end

function DragonBattleS11Controller:getRedPointCount(keyStr)
    if not self.s11RedPointMap then return 0 end
    local rData = self.s11RedPointMap[keyStr]
    if rData and type(rData) == "table" then
        local count = 0
        for _, value in pairs(rData) do
            count = count + value
        end
        return count
    end
    return self.s11RedPointMap[keyStr] or 0
end

function DragonBattleS11Controller:setRedPointCount(keyStr, count, saveOpType, state, innerState)
    if not string.isNilOrEmpty(keyStr) then
        self.s11RedPointMap[keyStr] = count
    end

    if state~=nil then
        local redPotKeyStr = "m_s11RedPotSpr_"..state
        if innerState then -- 进入
            local kStr = string.format("%s_%d",redPotKeyStr, innerState)
            local subKeyStr = innerState==8 and "selectTime" or "enterBattle"
            self.s11RedPointMap[kStr][subKeyStr] = count
            keyStr = string.format("%s_%s",kStr, subKeyStr)
        else
            self.s11RedPointMap[redPotKeyStr] = count
            keyStr = redPotKeyStr
        end
    end

    if saveOpType < 0 then return end
    if saveOpType == 1 then
        local ymd = CCCommonUtilsForLua:call("timeStampToYMD", getWorldTime())
        local redDayCache = CCUserDefault:sharedUserDefault():getStringForKey(keyStr)
        if ymd ~= redDayCache then 
            CCUserDefault:sharedUserDefault():setStringForKey(keyStr, ymd)
        end
    elseif saveOpType == 2 then
        CCUserDefault:sharedUserDefault():setBoolForKey(keyStr, true)
    end
end

function DragonBattleS11Controller:getRedPointCountByState(state, innerState)
    if not self.s11RedPointMap then return 0 end
    local kStr = string.format("m_s11RedPotSpr_%d_%d",state, innerState)
    if state == DragonBattleState.prepare or state == DragonBattleState.fight then
        kStr = "m_s11RedPotSpr_dbJoin"
    end
    if not self.s11RedPointMap[kStr] then return 0 end

    local subKeyStr = innerState==8 and "selectTime" or "enterBattle"
    return self.s11RedPointMap[kStr][subKeyStr] or 0
end
------------------------------ 巨龙红点 end ------------------------------

function DragonBattleS11Controller:openDragonBattleCommonInfoView(titleId, infoDialogId)
	local params = {}
	params.title = getLang(titleId)
	params.info = getLang(infoDialogId) 
	params.ccbi = "DragonBattleS11CommonInfoViewNew.ccbi"
	params.txtColor = cc.c3b(204, 240, 236)
	local view = Drequire("game.DressIntroduction.CommonInfoViewNewExp"):create(params)
	PopupViewController:addPopupView(view)
end

function DragonBattleS11Controller:getOwnTeamIdx(tbl)
	local idx = -1
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local selfAllianceId = playerInfo:call("getAllianceId")
	if selfAllianceId and tbl then
		for k, v in ipairs(tbl.team or {}) do
			if v.allianceId == selfAllianceId then
				idx = k
			end
		end
	end

	return idx
end

function DragonBattleS11Controller:getFightNameByType(fightType, isDId)
	local name = fightType == "1" and "52525572" or "52525571"
    name = isDId and name or getLang(name)
	return name
end

function DragonBattleS11Controller:getIntroduceByType(fightType)
    local keyStr = fightType == "1" and "k24" or "k23"
    local str = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "dragon_S8", keyStr)
    return str
end

function DragonBattleS11Controller:showView()
    if DynamicResourceController2:call("checkDynamicResource", "DragonBattleS11_face") then
        CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_julongyure_face")
        CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_face")
        CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_face2")
        CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_julongyurelong_face")
        CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_draw_face")
        -- if CCCommonUtilsForLua:isFunOpenByKey("dragon_joinnew_s11") then
            local view = Drequire("game.dragonBattle.S11.DragonBattleJoinViewLua"):create()
            PopupViewController:addPopupInView(view)
        -- else
        --     local dict = CCDictionary:create()
        --     dict:setObject(CCString:create("DragonBattleJoinView"), "name")
        --     LuaController:call("openPopViewInLua", dict)
        -- end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
    end
end

function DragonBattleS11Controller:reqRroupRank()
    local cmd = DragonBattleGroupRankCommand:create()
    cmd:send()
    GameController:call("showWaitInterface")
end

function DragonBattleS11Controller:reqAdditionDetail()
    local cmd = DragonBattleAdditionDetailCommand:create()
    cmd:send()
    GameController:call("showWaitInterface")
end

function DragonBattleS11Controller:reqTeamPlayerRank()
    local cmd = DragonBattleTeamPlayerRankCommand:create()
    cmd:send()
    GameController:call("showWaitInterface")
end

return DragonBattleS11Controller
