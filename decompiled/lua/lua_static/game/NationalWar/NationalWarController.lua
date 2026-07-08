local NationalWarController = class("NationalWarController")
-------------------------------------------- 离开国战服协议 --------------------------------------------
local NATIONALWAR_LEAVE_COMMAND = "dragonWorld.leave"
local NationalWarLeaveCommand = class("NationalWarLeaveCommand", LuaCommandBase)

function NationalWarLeaveCommand.create()
    local ret = NationalWarLeaveCommand.new()
    ret:initWithName(NATIONALWAR_LEAVE_COMMAND)
    return ret
end

function NationalWarLeaveCommand:handleReceive(dict)
    MyPrint("NationalWarLeaveCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NATIONALWAR_LEAVE_COMMAND then
        MyPrint("NationalWarLeaveCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("NationalWarLeaveCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"NationalWarLeaveCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end

    SceneController:call("setChangeSceneType", BattleChangeType.OwnServer)
    GameController:call("crossServerHandler", params, true)
    
    return true
end
-------------------------------------------- 离开国战服协议 --------------------------------------------
-------------------------------------------- 进入国战服协议 --------------------------------------------
local NATIONALWAR_ENTER_COMMAND = "dragonWorld.enter"
local NationalWarEnterCommand = class("NationalWarEnterCommand", LuaCommandBase)

function NationalWarEnterCommand.create()
    local ret = NationalWarEnterCommand.new()
    ret:initWithName(NATIONALWAR_ENTER_COMMAND)
    return ret
end

function NationalWarEnterCommand:handleReceive(dict)
	MyPrint("NationalWarEnterCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NATIONALWAR_ENTER_COMMAND then
    	MyPrint("NationalWarEnterCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("NationalWarEnterCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"NationalWarEnterCommand tbl")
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
-------------------------------------------- 进入国战服协议 --------------------------------------------

---------------------------大地图数据---------------------------
local NationalWarWorldMapInfoMsg = "dragonWorld.bigWorldMap"
local NationalWarWorldMapInfoCmd = class("NationalWarWorldMapInfoCmd", LuaCommandBase)
function NationalWarWorldMapInfoCmd.create(callBack)
    dump("NationalWarWorldMapInfoCmd.create+++")
    local ret = NationalWarWorldMapInfoCmd.new()
    ret._callBack = callBack
    ret:initWithName(NationalWarWorldMapInfoMsg)
    return ret
end

function NationalWarWorldMapInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if (type(tbl) == "boolean") then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

function NationalWarController:reqWorldMapInfo()
    local function callBackFunc( tbl )
        dump(tbl,"reqMainData callBackFunc+++",10)
        self:setMapInfo(tbl)
        CCSafeNotificationCenter:postNotification(NationalWarWorldMapInfoMsg)
    end
    
    local cmd = NationalWarWorldMapInfoCmd.create(callBackFunc)
    cmd:send()
end
---------------------------------------------------------

---------------------------个人任务数据---------------------------
local NationalWarPersonalTaskInfoMsg = "newtask.info"
local NationalWarPersonalTaskInfoCmd = class("NationalWarPersonalTaskInfoCmd", LuaCommandBase)
function NationalWarPersonalTaskInfoCmd.create(callBack)
    dump("NationalWarPersonalTaskInfoCmd.create+++")
    local ret = NationalWarPersonalTaskInfoCmd.new()
    ret._callBack = callBack
    ret:initWithName(NationalWarPersonalTaskInfoMsg)
    ret:putParam("type", CCString:create("123")) -- 临时用
    return ret
end

function NationalWarPersonalTaskInfoCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("NationalWarPersonalTaskInfoCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("NationalWarRemoveWait")
        return tbl
    end

    CCSafeNotificationCenter:postNotification("NationalWarPersonalTaskInfoMsg", params)
    return true
end

function NationalWarController:reqPersonalTaskInfo()
    local function callBackFunc( tbl )
    end
    
    local cmd = NationalWarPersonalTaskInfoCmd.create(callBackFunc)
    cmd:send()
end
---------------------------------------------------------

---------------------------个人任务领奖---------------------------
local NationalWarGetPersonalTaskRewardMsg = "newtask.reward"
local NationalWarGetPersonalTaskRewardCmd = class("NationalWarGetPersonalTaskRewardCmd", LuaCommandBase)
function NationalWarGetPersonalTaskRewardCmd.create(id)
    dump("NationalWarGetPersonalTaskRewardCmd.create+++")
    local ret = NationalWarGetPersonalTaskRewardCmd.new()
    ret:initWithName(NationalWarGetPersonalTaskRewardMsg)
    ret:putParam("type", CCString:create("123")) -- 临时用
    ret:putParam("taskId", CCInteger:create(id))
    return ret
end

function NationalWarGetPersonalTaskRewardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("NationalWarGetPersonalTaskRewardCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("NationalWarRemoveWait")
        return tbl
    end

    CCSafeNotificationCenter:postNotification("NationalWarGetPersonalTaskRewardMsg", params)
    if tbl.reward then
		createTableFlyReward(tbl.reward)
	end
    return true
end

function NationalWarController:getPersonalTaskReward(taskId)
    local cmd = NationalWarGetPersonalTaskRewardCmd.create(taskId)
    cmd:send()
end
---------------------------------------------------------

---------------------------王国BUFF任务数据---------------------------
local NationalWarKingBuffMsg = "dragonWorld.taskInfo"
local NationalWarKingBuffCmd = class("NationalWarKingBuffCmd", LuaCommandBase)
function NationalWarKingBuffCmd.create(callBack)
    dump("NationalWarKingBuffCmd.create+++")
    local ret = NationalWarKingBuffCmd.new()
    ret._callBack = callBack
    ret:initWithName(NationalWarKingBuffMsg)
    return ret
end

function NationalWarKingBuffCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("NationalWarKingBuffCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        CCSafeNotificationCenter:postNotification("NationalWarRemoveWait")
        return tbl
    end

    CCSafeNotificationCenter:postNotification("NationalWarKingBuffMsg", params)
    return true
end

function NationalWarController:reqKingBuff()
    local function callBackFunc( tbl )
    end
    
    local cmd = NationalWarKingBuffCmd.create(callBackFunc)
    cmd:send()
end
---------------------------------------------------------

---------------------------战斗阶段数据---------------------------
local NationalWarCombatPhaseMsg = "dragonWorld.info"
local NationalWarCombatPhaseCmd = class("NationalWarCombatPhaseCmd", LuaCommandBase)
function NationalWarCombatPhaseCmd.create(callBack)
    dump("NationalWarCombatPhaseCmd.create+++")
    local ret = NationalWarCombatPhaseCmd.new()
    ret._callBack = callBack
    ret:initWithName(NationalWarCombatPhaseMsg)
    return ret
end

function NationalWarCombatPhaseCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    Dprint("NationalWarCombatPhaseCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("NationalWarCombatPhaseMsg", params)
    return true
end

function NationalWarController:reqCombatPhase()
    local function callBackFunc( tbl )
    end
    
    local cmd = NationalWarCombatPhaseCmd.create(callBackFunc)
    cmd:send()
end
---------------------------------------------------------

---------------------------占领记录----------------------------
local NationalOccupyInfoMsg = "dragonWorld.occupyList"
local NationalOccupyInfoCmd = class("NationalOccupyInfoCmd", LuaCommandBase)

function NationalOccupyInfoCmd:create()
	local ret = NationalOccupyInfoCmd.new()
	ret:initWithName(NationalOccupyInfoMsg)
	return ret
end

function NationalOccupyInfoCmd:handleReceive(dict)
	Dprint("NationalOccupyInfoCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalOccupyInfoCmd:handleReceive | parse tbl=", tbl)
	if (type(tbl) == "boolean") then
		return tbl
	end

	dump(tbl, "NationalOccupyInfoCmd params")
	CCSafeNotificationCenter:postNotification("NationalOccupyInfoMsg", params)
end 

-------------------------请求王座信息--------------------------------------
local NationalWarPalaceMsg = "dragonWorld.kingInfo"
local NationalWarPalaceCmd = class("NationalWarPalaceCmd", LuaCommandBase)
function NationalWarPalaceCmd:create()
	local ret = NationalWarPalaceCmd.new()
	ret:initWithName(NationalWarPalaceMsg)
	return ret
end

function NationalWarPalaceCmd:handleReceive(dict)
	Dprint("NationalWarPalaceCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalWarPalaceCmd:handleReceive | parse tbl=", tbl)
	if (type(tbl) == "boolean") then
		return tbl
	end

	dump(tbl, "NationalWarPalaceCmd params")

	CCSafeNotificationCenter:postNotification("NationalWarPalaceMsg", params)
end
-----------------------------------------------------------------

-----------------------请求礼包发送信息-----------------------------
local NationalWarRewardMsg = "dragonWorld.awardInfo"
local NationalWarRewardCmd = class("NationalWarRewardCmd", LuaCommandBase)
function NationalWarRewardCmd:create()
	local ret = NationalWarRewardCmd.new()
	ret:initWithName(NationalWarRewardMsg)
	return ret
end

function NationalWarRewardCmd:handleReceive(dict)
	Dprint("NationalWarRewardCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalWarRewardCmd:handleReceive | parse tbl=", tbl)
	if (type(tbl) == "boolean") then
		return tbl
	end

	dump(tbl, "NationalWarRewardCmd params")

	CCSafeNotificationCenter:postNotification("NationalWarRewardMsg", params)
end
-----------------------------------------------------------------

---------------------发送礼包-------------------------------------
local NationalWarRewardGiveMsg = "dragonWorld.giveAward"
local NationalWarRewardGiveCmd = class("NationalWarRewardGiveCmd", LuaCommandBase)
function NationalWarRewardGiveCmd:create(awardId, serverId, name)
	local ret = NationalWarRewardGiveCmd.new()
	ret:initWithName(NationalWarRewardGiveMsg)
    ret:putParam("awardId", CCString:create(tostring(awardId)))
    ret:putParam("serverId", CCString:create(tostring(serverId)))
	ret:putParam("name", CCString:create(name))
	return ret
end

function NationalWarRewardGiveCmd:handleReceive(dict)
	Dprint("NationalWarRewardGiveCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalWarRewardGiveCmd:handleReceive | parse tbl=", tbl)
	if (type(tbl) == "boolean") then
		if tbl == true then
    		CCSafeNotificationCenter:postNotification("NationalWarRemoveWait")
    	end
		return tbl
	end

	dump(tbl, "NationalWarRewardGiveCmd params")
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("138454"))
	CCSafeNotificationCenter:postNotification("NationalWarRewardGiveMsg", params)
end
-----------------------------------------------------------------

------------------------历任君主-------------------------------------
local NationalWarKingListMsg = "dragonWorld.kingList"
local NationalWarKingListCmd = class("NationalWarKingListCmd", LuaCommandBase)
function NationalWarKingListCmd:create()
	local ret = NationalWarKingListCmd.new()
	ret:initWithName(NationalWarKingListMsg)
	return ret
end

function NationalWarKingListCmd:handleReceive(dict)
	Dprint("NationalWarKingListCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalWarKingListCmd:handleReceive | parse tbl=", tbl)
	if (type(tbl) == "boolean") then
		return tbl
	end

	dump(tbl, "NationalWarKingListCmd params")
	CCSafeNotificationCenter:postNotification("NationalWarKingListMsg", params)
end
-----------------------------------------------------------------

----------------------战场建筑详情-----------------------------------
local NationalWarBuildMsg = "dragonWorld.towerInfo"
local NationalWarBuildCmd = class("NationalWarBuildCmd", LuaCommandBase)
function NationalWarBuildCmd:create(pointId)
	local ret = NationalWarBuildCmd.new()
	ret:initWithName(NationalWarBuildMsg)
	ret:putParam("pointId", CCInteger:create(pointId))
	return ret
end

function NationalWarBuildCmd:handleReceive(dict)
	Dprint("NationalWarBuildCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalWarBuildCmd:handleReceive | parse tbl=", tbl)
	if (type(tbl) == "boolean") then
		return tbl
	end

	dump(tbl, "NationalWarBuildCmd params")
	CCSafeNotificationCenter:postNotification("NationalWarBuildMsg", params)
end
-----------------------------------------------------------------

------------------------参拜命令-------------------------------------
local NationalWarKingVisitMsg = "dragonWorld.visit"
local NationalWarKingVisitCmd = class("NationalWarKingVisitCmd", LuaCommandBase)
function NationalWarKingVisitCmd:create()
	local ret = NationalWarKingVisitCmd.new()
	ret:initWithName(NationalWarKingVisitMsg)
	return ret
end

function NationalWarKingVisitCmd:handleReceive(dict)
	Dprint("NationalWarKingVisitCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalWarKingVisitCmd:handleReceive | parse tbl=", tbl)
	if (type(tbl) == "boolean") then
		return tbl
	end
    if tbl.reward then
		createTableFlyReward(tbl.reward)
	end
	dump(tbl, "NationalWarKingVisitCmd params")
	CCSafeNotificationCenter:postNotification("NationalWarKingVisitMsg", params)
end
-----------------------------------------------------------------

------------------------跨服boss详情-------------------------------
local NationalWarBossDataMsg = "serverboss.bossData"
local NationalWarBossDataCmd = class("NationalWarBossDataCmd", LuaCommandBase)
function NationalWarBossDataCmd:create(index)
	local ret = NationalWarBossDataCmd.new()
    NationalWarBossDataMsg = NationalWarController.getInstance():replaceStringBySeaType(NationalWarBossDataMsg)
    ret:initWithName(NationalWarBossDataMsg)
    ret:putParam("index", CCInteger:create(atoi(index)))
	return ret
end

function NationalWarBossDataCmd:handleReceive(dict)
	Dprint("NationalWarBossDataCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalWarBossDataCmd:handleReceive | parse tbl=", tbl)
	if type(tbl) == "boolean" then return tbl end

	dump(tbl, "NationalWarBossDataCmd params")
	CCSafeNotificationCenter:postNotification("MainInfoView:updateView", params)
end
-----------------------------------------------------------------

------------------------跨服boss领奖-------------------------------
local NationalWarBossRewardMsg = "serverboss.bossReward"
local NationalWarBossRewardCmd = class("NationalWarBossRewardCmd", LuaCommandBase)
function NationalWarBossRewardCmd:create(rewardIndex)
	local ret = NationalWarBossRewardCmd.new()
    NationalWarBossRewardMsg = NationalWarController.getInstance():replaceStringBySeaType(NationalWarBossRewardMsg)
    ret:initWithName(NationalWarBossRewardMsg)
    ret:putParam("rewardIndex", CCInteger:create(atoi(rewardIndex)))
	return ret
end

function NationalWarBossRewardCmd:handleReceive(dict)
	Dprint("NationalWarBossRewardCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalWarBossRewardCmd:handleReceive | parse tbl=", tbl)
    if type(tbl) == "boolean" then return tbl end
    dump(tbl, "NationalWarBossRewardCmd params")
    if tbl.rewardArray then createTableFlyReward(tbl.rewardArray) end
end
-----------------------------------------------------------------

------------------------跨服boss排行-------------------------------
local NationalWarBossRankMsg = "serverboss.member"
local NationalWarBossRankCmd = class("NationalWarBossRankCmd", LuaCommandBase)
function NationalWarBossRankCmd:create()
	local ret = NationalWarBossRankCmd.new()
    NationalWarBossRankMsg = NationalWarController.getInstance():replaceStringBySeaType(NationalWarBossRankMsg)
    ret:initWithName(NationalWarBossRankMsg)
	return ret
end

function NationalWarBossRankCmd:handleReceive(dict)
	Dprint("NationalWarBossRankCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalWarBossRankCmd:handleReceive | parse tbl=", tbl)
    if type(tbl) == "boolean" then return tbl end
    dump(tbl, "NationalWarBossRankCmd params")
    CCSafeNotificationCenter:postNotification("RankView:updateView", params)
end
-----------------------------------------------------------------

------------------------更新时间状态-------------------------------
local NationalWarStateMsg = "dragonWorld.stateInfo"
local NationalWarStateCmd = class("NationalWarStateCmd", LuaCommandBase)
function NationalWarStateCmd.create(callBack)
    local ret = NationalWarStateCmd.new()
    ret._callBack = callBack
    ret:initWithName(NationalWarStateMsg)
	return ret
end

function NationalWarStateCmd:handleReceive(dict)
	Dprint("NationalWarStateCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalWarStateCmd:handleReceive | parse tbl=", tbl)
    if type(tbl) == "boolean" then return tbl end
    dump(tbl, "NationalWarStateCmd params")
    if self._callBack then
        self._callBack(tbl)
    end
end
-----------------------------------------------------------------

------------------------领取占领圣坛的奖励-------------------------------
local NationalWarGetTowerRewardMsg = "dragonWorld.dayAward"
local NationalWarGetTowerRewardCmd = class("NationalWarGetTowerRewardCmd", LuaCommandBase)
function NationalWarGetTowerRewardCmd:create()
	local ret = NationalWarGetTowerRewardCmd.new()
    ret:initWithName(NationalWarGetTowerRewardMsg)
	return ret
end

function NationalWarGetTowerRewardCmd:handleReceive(dict)
	Dprint("NationalWarGetTowerRewardCmd:handleReceive")

	local tbl, params = self:parseMsg(dict, true)
	Dprint("NationalWarGetTowerRewardCmd:handleReceive | parse tbl=", tbl)
    if type(tbl) == "boolean" then return tbl end
    dump(tbl, "NationalWarGetTowerRewardCmd params")

    if tbl.reward then
		createTableFlyReward(tbl.reward)
    end
    
    CCSafeNotificationCenter:postNotification("NationalWarGetTowerRewardMsg", params)
end
-----------------------------------------------------------------

------------------------最强王国排行榜-------------------------------
local NationalWarScoreRankMsg = "dragonWorld.scoreInfo"
local NationalWarScoreRankCmd = class("NationalWarScoreRankCmd", LuaCommandBase)
function NationalWarScoreRankCmd:create()
	local ret = NationalWarScoreRankCmd.new()
    ret:initWithName(NationalWarScoreRankMsg)
	return ret
end

function NationalWarScoreRankCmd:handleReceive(dict)

	local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        CCSafeNotificationCenter:postNotification("NationalWarScoreRankFailMsg", params)
        return true
    end
    
    CCSafeNotificationCenter:postNotification("NationalWarScoreRankSuccessMsg", params)
end
-----------------------------------------------------------------

------------------------最强王国排行榜领奖-------------------------------
local NationalWarGetRankScoreRewardMsg = "dragonWorld.scoreAward"
local NationalWarGetRankScoreRewardCmd = class("NationalWarGetRankScoreRewardCmd", LuaCommandBase)
function NationalWarGetRankScoreRewardCmd:create(rewardIndex)
	local ret = NationalWarGetRankScoreRewardCmd.new()
    ret:initWithName(NationalWarGetRankScoreRewardMsg)
    ret:putParam("id", CCString:create(rewardIndex))
	return ret
end

function NationalWarGetRankScoreRewardCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end

    if tbl.reward then
		createTableFlyReward(tbl.reward)
    end
    
    CCSafeNotificationCenter:postNotification("NationalWarGetRankScoreRewardMsg", params)
end
-----------------------------------------------------------------


local _NationalWarController_ = _NationalWarController_ or nil
function NationalWarController.getInstance()
    if not _NationalWarController_ then
        _NationalWarController_ = NationalWarController.new()
    end
    return _NationalWarController_
end

function NationalWarController:ctor()
    self.serverList = {} --服务器列表
    self.dragonWorldList = {} --一级战场
    self.overlordList = {} --二级战场
    self.emperor = {} --中心王座
    self.ek_battle_et = 0 -- 入口阶段结束时间
    self.ek_battle_st = 0 -- 入口阶段开始时间
end

function NationalWarController:setMapInfo(tbl)
    self.serverList = tbl.serverList --服务器列表
    self.dragonWorldList = tbl.dragonWorldList --一级战场
    self.overlordList = tbl.overlordList --二级战场
    self.emperor = tbl.emperor --中心王座
end

function NationalWarController:purge()
	self.serverList  = nil
	self.dragonWorldList = nil
	self.overlordList = nil
    self.emperor = nil
end

function NationalWarController:getServerCityIcon(targetServerId)
    local cityIconIndex = 1
    local m_serverListMap = WorldController:call("getInstance"):getProperty("m_serverListMap")
    for k, v in pairs(m_serverListMap) do
        local serverId = v:getProperty("serverId")
        if targetServerId == serverId then
            cityIconIndex = v:getProperty("cityIconIndex")
            break
        end
    end
    return cityIconIndex
end

function NationalWarController:isInNationalServerMap()
    local isIn = false
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_NATIONALWAR then
        isIn = true
    end
    return isIn
end

function NationalWarController:outNationalWarServerMap()
    if self:isInNationalServerMap() == true then
        self:leaveNationalWarServer()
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

function NationalWarController:gotoNaitonalWarServerMap(pos)
    local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
    mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
    local cityLimit = ActivityController:call("getInstance"):getProperty("ek_lv_limit")

	if cityLimit and mainCityLv < cityLimit then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9200787",cityLimit))
    else
        if self:isInNationalServerMap() == false then
            self:enterNationalWarServer()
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

-- 离开国战服
function NationalWarController:leaveNationalWarServer()
    -- 提示时间
    local function confirmFunc()
        local NationalWarLeaveCommand = NationalWarLeaveCommand.create()
        NationalWarLeaveCommand:send()
        GameController:call("showWaitInterface")
    end
    local timeConfig = ActivityController:call("getInstance"):getProperty("ek_enter_cd_config") /1000
    if CCCommonUtilsForLua:isFunOpenByKey("ek_enter_cd") then
        local dialog = YesNoDialog:call("show", getLang("9200851", format_time(timeConfig)), cc.CallFunc:create(confirmFunc))
    else
        confirmFunc()
    end
end

-- 进入国战服
function NationalWarController:enterNationalWarServer()
    -- 先检查资源下载(暂时屏蔽)
    -- if DynamicResourceController2:call("checkDynamicResource", "NationalWar_face") == false then
	-- 	CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
	-- 	return 
    -- end
    
    -- 跨服不能进国战
    if PlayerInfoController:getCrossFightSrcServerId() ~= -1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115869"))
        return
    else
        -- 判断时间限制
        local function confirmFunc()
            local NationalWarEnterCommand = NationalWarEnterCommand.create()
            NationalWarEnterCommand:send()
            GameController:call("showWaitInterface")
        end
        
        local now = WorldController:call("getInstance"):call("getTime") / 1000
        local endTime = ActivityController:call("getInstance"):getProperty("ek_enter_cd") /1000
        if now < endTime and CCCommonUtilsForLua:isFunOpenByKey("ek_enter_cd") then
            local str = format_time(endTime - now)
            local dialog = YesNoDialog:call("show", getLang("9200852", str), nil)
        else
            local dialog = YesNoDialog:call("show", getLang("140013"), cc.CallFunc:create(confirmFunc))
        end
    end
end

--请求圣坛和王座占领数据
function NationalWarController:requestOccupyData()
	local reqCmd = NationalOccupyInfoCmd:create()
	reqCmd:send()
end

--请求宫殿数据
function NationalWarController:requestHororData()
	local reqCmd = NationalWarPalaceCmd:create()
	reqCmd:send()
end

--请求礼包发送信息
function NationalWarController:requestGiftData()
	local reqCmd = NationalWarRewardCmd:create()
	reqCmd:send()
end

--发送礼包
function NationalWarController:giveGift2Someone(awardId, serverId, name)
	local giveCmd = NationalWarRewardGiveCmd:create(awardId, serverId, name)
	giveCmd:send()
end

--请求历代霸主/帝王
function NationalWarController:requestKingListData()
	local reqCmd = NationalWarKingListCmd:create()
	reqCmd:send()
end

--请求建筑数据
function NationalWarController:reqBuildData(pointId)
	local reqCmd = NationalWarBuildCmd:create(pointId)
	reqCmd:send()
end

-- 参拜国王得到奖励
function NationalWarController:reqKingVisitData()
	local reqCmd = NationalWarKingVisitCmd:create()
	reqCmd:send()
end

-- 跨服boss详情
function NationalWarController:reqBossData(index)
    local reqCmd = NationalWarBossDataCmd:create(index)
    reqCmd:send()
end

-- 跨服boss领奖
function NationalWarController:reqBossReward(rewardIndex)
    local reqCmd = NationalWarBossRewardCmd:create(rewardIndex)
    reqCmd:send()
end

-- 跨服boss排名
function NationalWarController:reqBossRank()
    local reqCmd = NationalWarBossRankCmd:create()
    reqCmd:send()
end

-- 战斗阶段命令
function NationalWarController:reqWarStateInfo()
    local function callBackFunc( tbl )
        dump(tbl,"reqMainData callBackFunc+++",10)
        self:setWarStateInfo(tbl)
    end
    
    local reqCmd = NationalWarStateCmd.create(callBackFunc)
    reqCmd:send()
end

-- 设置阶段时间
function NationalWarController:setWarStateInfo(tbl)
    if tbl.ek_battle_et then
        self.ek_battle_et = tonumber(tbl.ek_battle_et)
    end

    if tbl.ek_battle_st then
        self.ek_battle_st = tonumber(tbl.ek_battle_st)
    end
end

-- 获取时间
function NationalWarController:getStateTime(type) 
    if type == 1 then
        return math.max(self.ek_battle_st, ActivityController:call("getInstance"):getProperty("ek_battle_st"))
    else
        return math.max(self.ek_battle_et, ActivityController:call("getInstance"):getProperty("ek_battle_et"))
    end
end

-- 国战优化
function NationalWarController:isNewTowerOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("ek_tower_effect")
end

-- 领取占领圣坛的奖励
function NationalWarController:getTowerReward()
    local reqCmd = NationalWarGetTowerRewardCmd:create()
    reqCmd:send()
end

-- 获取道具奖励基础值和加成值
function NationalWarController:getTowerGoodsRewardValue()
    -- 道具奖励基础值
    local k4 = CCCommonUtilsForLua:call("getParamByGroupAndKey", "ek_setting", "name", "ek_tower_effect", "k4")
    local baseValue = tonumber(k4) or 0
    local addValue = 0
    local limitTower = 8
	-- 道具奖励加成值
    local k1 = CCCommonUtilsForLua:call("getParamByGroupAndKey", "ek_setting", "name", "ek_tower_buff", "k1")
    local arr_k1 = string.split(k1, "|")
    for i=1, #arr_k1 do
        local one_k1 = arr_k1[i]
        local arr_one_k1 = string.split(one_k1, ";")
        if tonumber(arr_one_k1[1]) == 4 then
            addValue = tonumber(arr_one_k1[3]) or 0
        end
    end
    local k2 = CCCommonUtilsForLua:call("getParamByGroupAndKey", "ek_setting", "name", "ek_tower_buff", "k2")
    limitTower = tonumber(k2)
    return baseValue,addValue,limitTower
end

-- 最强王国是否开启
function NationalWarController:isScoreRankOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("ek_score_task_on")
end

-- 最强王国排行榜
function NationalWarController:getScoreRankData()
    local reqCmd = NationalWarScoreRankCmd:create()
    reqCmd:send()
end

-- 领取最强王国排行榜奖励
function NationalWarController:getScoreRankReward(rewardIndex)
    local reqCmd = NationalWarGetRankScoreRewardCmd:create(rewardIndex)
    reqCmd:send()
end

function NationalWarController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function NationalWarController:getIconConfig()
	return {iconName = "game.UIComponent.NationalWarActEnterIcon", iconType = 5}
end

function NationalWarController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

-- 是否远征
function NationalWarController:isInExpedition()
    local isIn = false
    local getActObj = ActivityController:call("getActObj", "57155")
    if getActObj then
        isIn = ActivityController:call("getInstance"):call("getFortressStage") >=3 and
        ActivityController:call("getInstance"):call("getFortressStage") <=8
    end
    return isIn
end

function NationalWarController:createUIIcon()
    if not CCCommonUtilsForLua:isFunOpenByKey("ek_war_main") 
    or self:isInExpedition() then
        return 
    end

	local function create() self:tryCreateIcon() end
	local function destory() self:tryDestroyIcon() end

    local now = WorldController:call("getInstance"):call("getTime")
    local startTime = self:getStateTime(1)
    local endTime = self:getStateTime(2)
	if (now >= startTime and now < endTime) or self:isInNationalServerMap() then
		create()

		DataController.TimeEventController:addTimeListener({
			key = "nationalWarEnterIconTimer",
			time = endTime/1000,
			_callBack = destory,
		})
	elseif now < startTime or now > endTime then
		DataController.TimeEventController:addTimeListener({
			key = "nationalWarEnterIconTimer",
			time = startTime/1000,
			_callBack = create,
		})
	end
end

function NationalWarController:replaceStringBySeaType(str)
    local strTbl = {
        ["ek_resource_base"] = "sa_resource_base",
        ["serverboss.bossData"] = "saserverboss.bossData",
        ["serverboss.bossReward"] = "saserverboss.bossReward",
        ["serverboss.member"] = "saserverboss.member",
    }
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_SEA_WAR then
        str = strTbl[str] or str
    end
    return str
end

function NationalWarController:isNewSeaWar()
    local isNew = false 
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_SEA_WAR 
    or serverType == ServerType.SERVER_SEA_WAR_KING then
        isNew = true
    end
    return isNew
end

return NationalWarController
