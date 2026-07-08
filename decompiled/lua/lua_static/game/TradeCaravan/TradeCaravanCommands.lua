local TradeCaravanCommands = class("TradeCaravanCommands")

----登录----
local LoginSynCmd = class("LoginSynCmd", LuaCommandBase)
function LoginSynCmd:send2Server()
    local cmd = LoginSynCmd.new()
    cmd:initWithName("convoy.login")
    cmd:send()
end

function LoginSynCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.TradeCaravan.TradeCaravanController").getInstance():initQueue(tbl.convoyData)
    require("game.TradeCaravan.TradeCaravanController").getInstance():setConvoyData(tbl)
    CCSafeNotificationCenter:postNotification("TradeCaravanView_getConvoyData_callback")
    return true
end

----创建镖车----
local NewCaravanCmd = class("NewCaravanCmd", LuaCommandBase)
function NewCaravanCmd:send2Server()
    local cmd = NewCaravanCmd.new()
    cmd:initWithName("convoy.newCaravan")
    cmd:send()
end

function NewCaravanCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.TradeCaravan.TradeCaravanController").getInstance():setCaravanData(tbl)
    CCSafeNotificationCenter:postNotification("TradeCaravanView_newCaravanCmd_callback")
    CCSafeNotificationCenter:postNotification("TradeCaravanView_refreshSelfCar")
    return true
end

----押镖----
local RecieveCmd = class("RecieveCmd", LuaCommandBase)
function RecieveCmd:send2Server(data)
    local cmd = RecieveCmd.new()
    cmd:initWithName("convoy.startCaravan")
    cmd:putParam("uuid", CCString:create(data.uuid))
    cmd:putParam("generalId", CCString:create(data.generalId))
    cmd:putParam("petDragonUid", CCString:create(data.petDragonUid))
    cmd:putParam("aormationId", CCString:create(data.aormationId))
    if not string.isNilOrEmpty(data.battleBookUuid) then
        cmd:putParam("battleBookUuid", CCString:create(data.battleBookUuid))
    end
    if isFunOpenByKey('formation_train') then
        local formationTrain = tonumber(data.aormationId)
        if formationTrain then
            cmd:putParam("formationTrain",CCInteger:create(formationTrain))
        end
    end 
    cmd.soldiers = data.soldiers
    cmd:putParam("soldiers", luaToDict4Cmd(data.soldiers))
	cmd:send()
end

function RecieveCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "convoy.startCaravan" then
		return false
	end
	
    local function posEvent(str)
        local dict1 = CCDictionary:create()
        dict1:setObject(CCString:create(str), "success")
        CCSafeNotificationCenter:postNotification("TradeCaravanView_recieve_callback", dict1)
    end

	local params = dict:objectForKey("params")
	if nil == params then
        posEvent("0")
		return true
    end
    
    local tbl = dictToLuaTable(params)
    if tbl.errorCode and tbl.errorCode ~= "" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(tbl.errorCode))
        posEvent("0")
        return true
    end

    -- local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
    -- local index = WorldController:call("getIndexByPoint", selfPoint)
	-- if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
    --     PopupViewController:call("removeAllPopupView")
	-- 	WorldMapView:call("instance"):call("gotoTilePoint", selfPoint)
	-- else
	-- 	SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
	-- end

    --跟踪接镖队伍
    -- if tbl.data.uuid then
    --     require("game.TradeCaravan.TradeCaravanController").getInstance().followMarchId = tbl.data.uuid
    --     require("game.TradeCaravan.TradeCaravanController").getInstance().willShowMarchId = tbl.data.uuid
    -- end

    require("game.TradeCaravan.TradeCaravanController").getInstance():setRunningCarData(tbl)
    posEvent("1")
    require("game.TradeCaravan.TradeCaravanController").getInstance():updateRedPointEvent()

    return true
end 

----抢镖----
local AttackCmd = class("AttackCmd", LuaCommandBase)
function AttackCmd:send2Server(data)
    local cmd = AttackCmd.new()
    cmd:initWithName("convoy.attack")
    cmd:putParam("uuid", CCString:create(data.uuid))
    cmd:putParam("generalId", CCString:create(data.generalId))
    cmd:putParam("petDragonUid", CCString:create(data.petDragonUid))
    cmd:putParam("aormationId", CCString:create(data.aormationId))
    if not string.isNilOrEmpty(data.battleBookUuid) then
        cmd:putParam("battleBookUuid", CCString:create(data.battleBookUuid))
    end
    if isFunOpenByKey('formation_train') then
        local formationTrain = tonumber(data.aormationId)
        if formationTrain then
            cmd:putParam("formationTrain",CCInteger:create(formationTrain))
        end
    end 
    cmd.soldiers = data.soldiers
    cmd:putParam("soldiers", luaToDict4Cmd(data.soldiers))
	cmd:send()
end

function AttackCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "convoy.attack" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
    end
    
    local tbl = dictToLuaTable(params)
    if tbl.errorCode and tbl.errorCode ~= "" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(tbl.errorCode))
        return true
    end

    require("game.TradeCaravan.TradeCaravanController").getInstance():setAttackResult(tbl)

    return true
end 

----获取镖车列表----
local GetTargetsCmd = class("GetTargetsCmd", LuaCommandBase)
function GetTargetsCmd:send2Server(isAuto)
    GetTargetsCmd.isAuto = isAuto
    local cmd = GetTargetsCmd.new()
    cmd:initWithName("convoy.getTargets")
    cmd:putParam("auto", CCInteger:create(isAuto))
    cmd:send()
end

function GetTargetsCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.TradeCaravan.TradeCaravanController").getInstance():setTargets(tbl.data, GetTargetsCmd.isAuto)
    CCSafeNotificationCenter:postNotification("TradeCaravanView_getTargets_callback")
    require("game.TradeCaravan.TradeCaravanController").getInstance():updateRedPointEvent()
    return true
end

----获取活动信息----
local GetActivityDataCmd = class("GetActivityDataCmd", LuaCommandBase)
function GetActivityDataCmd:send2Server()
    local cmd = GetActivityDataCmd.new()
    cmd:initWithName("convoy.activityData")
    cmd:send()
end

function GetActivityDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.TradeCaravan.TradeCaravanController").getInstance():setActivityData(tbl)
    CCSafeNotificationCenter:postNotification("TradeCaravanView_getActivityData_callback")
    return true
end

----获取灰度奖励----
local GetCompensationRewardCmd = class("GetCompensationRewardCmd", LuaCommandBase)
function GetCompensationRewardCmd:send2Server()
    local cmd = GetCompensationRewardCmd.new()
    cmd:initWithName("convoy.getCompensationReward")
    cmd:send()
end

function GetCompensationRewardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    if not table.isNilOrEmpty(tbl.data.rewards) then
        createTableFlyReward(tbl.data.rewards)
    end
    require("game.TradeCaravan.TradeCaravanController").getInstance():refreshActivityData(tbl)
    CCSafeNotificationCenter:postNotification("TradeCaravanView_getCompensationReward_callback")
    return true
end

----刷新镖车---
local RefreshCaravanCmd = class("RefreshCaravanCmd", LuaCommandBase)
function RefreshCaravanCmd:send2Server(uuid)
    local cmd = RefreshCaravanCmd.new()
    cmd:initWithName("convoy.refresh")
    cmd:putParam("uuid", CCString:create(uuid))
    cmd:send()
end

function RefreshCaravanCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.TradeCaravan.TradeCaravanController").getInstance():refreshCaravanData(tbl.data)
    CCSafeNotificationCenter:postNotification("TradeCaravanView_refreshCaravan_callback")
    return true
end

----领取镖车奖励----
local GetArrivalRewardCmd = class("GetArrivalRewardCmd", LuaCommandBase)
function GetArrivalRewardCmd:send2Server(uuid)
    local cmd = GetArrivalRewardCmd.new()
    cmd:initWithName("convoy.getArrivalReward")
    cmd:putParam("uuid", CCString:create(uuid))
    cmd:send()
end

function GetArrivalRewardCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.TradeCaravan.TradeCaravanController").getInstance():setTradeCaravanReward(tbl)
    CCSafeNotificationCenter:postNotification("TradeCaravanView_getArrivalReward_callback")
    return true
end

----获取成功记录----
local GetSuccessRecordCmd = class("GetSuccessRecordCmd", LuaCommandBase)
function GetSuccessRecordCmd:send2Server(page, pageSize)
    local cmd = GetSuccessRecordCmd.new()
    cmd:initWithName("convoy.getSuccessRecord")
    cmd:putParam("page", CCInteger:create(page))
    cmd:putParam("pageSize", CCInteger:create(pageSize))
    cmd:send()
end

function GetSuccessRecordCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.TradeCaravan.TradeCaravanController").getInstance():setSuccessRecord(tbl.data)
    CCSafeNotificationCenter:postNotification("TradeCaravanView_getSuccessRecord_callback")
    return true
end

----获取抢夺记录----
local GetRobHistoryCmd = class("GetRobHistoryCmd", LuaCommandBase)
function GetRobHistoryCmd:send2Server(page, pageSize)
    local cmd = GetRobHistoryCmd.new()
    cmd:initWithName("convoy.getUserRobHistory")
    cmd:putParam("page", CCInteger:create(page))
    cmd:putParam("pageSize", CCInteger:create(pageSize))
    cmd:send()
end

function GetRobHistoryCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.TradeCaravan.TradeCaravanController").getInstance():setUserRobHistory(tbl.data)
    CCSafeNotificationCenter:postNotification("TradeCaravanView_getRobHistory_callback")
    return true
end

----获取抢夺记录----
local GetCaravanRobHistoryCmd = class("GetCaravanRobHistoryCmd", LuaCommandBase)
function GetCaravanRobHistoryCmd:send2Server(uuid)
    local cmd = GetCaravanRobHistoryCmd.new()
    cmd:initWithName("convoy.getCaravanRobHistory")
    cmd:putParam("uuid", CCString:create(uuid))
    cmd:send()
end

function GetCaravanRobHistoryCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.TradeCaravan.TradeCaravanController").getInstance():setCaravanRobHistory(tbl.data.historyList)
    CCSafeNotificationCenter:postNotification("TradeCaravanView_getCaravanRobHistory_callback")
    return true
end

----刷新镖车被攻击数据----
local GetCaravanDetailCmd = class("GetCaravanDetailCmd", LuaCommandBase)
function GetCaravanDetailCmd:send2Server(array)
    local cmd = GetCaravanDetailCmd.new()
    cmd:initWithName("convoy.caravanDetail")
    local ret = CCArray:create()
    for index, value in ipairs(array) do
        ret:addObject(CCString:create(value))
    end 
    cmd:putParam("uuids", ret)
    cmd:send()
end

function GetCaravanDetailCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    require("game.TradeCaravan.TradeCaravanController").getInstance():updateCaravanDetail(tbl)
    CCSafeNotificationCenter:postNotification("TradeCaravanView_getCaravanDetailCmd_callback")
    return true
end

----获取战报----
local TradeCaravanMailReadCmd = class("TradeCaravanMailReadCmd", LuaCommandBase)
function TradeCaravanMailReadCmd.send2Server(uid)
    local cmd = TradeCaravanMailReadCmd.new()
    cmd:initWithName("mail.read")
    cmd:putParam("uid", CCString:create(tostring(uid)))
    cmd:send()
end

function TradeCaravanMailReadCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    require("game.TradeCaravan.TradeCaravanController").getInstance():openBattleReport(params)
    return true
end

------地图------
function TradeCaravanCommands:syncQueue()
    LoginSynCmd:send2Server()
end

function TradeCaravanCommands:newCaravan()
    NewCaravanCmd:send2Server()
end

function TradeCaravanCommands:getTargets(isAuto)
    GetTargetsCmd:send2Server(isAuto)
end

function TradeCaravanCommands:getActivityData()
    GetActivityDataCmd:send2Server()
end

function TradeCaravanCommands:getCompensationReward()
    GetCompensationRewardCmd:send2Server()
end

function TradeCaravanCommands:receive(cmdData)
    RecieveCmd:send2Server(cmdData)
end

function TradeCaravanCommands:attack(cmdData)
    AttackCmd:send2Server(cmdData)
end

function TradeCaravanCommands:getCaravanDetail(array)
    GetCaravanDetailCmd:send2Server(array)
end

function TradeCaravanCommands:refreshCaravan(uuid)
    RefreshCaravanCmd:send2Server(uuid)
end

function TradeCaravanCommands:getArrivalReward(uuid)
    GetArrivalRewardCmd:send2Server(uuid)
end

function TradeCaravanCommands:getSuccessRecord(page, pageSize)
    GetSuccessRecordCmd:send2Server(page, pageSize)
end

function TradeCaravanCommands:getRobHistory(page, pageSize)
    GetRobHistoryCmd:send2Server(page, pageSize)
end

function TradeCaravanCommands:getCaravanRobHistory(uuid)
    GetCaravanRobHistoryCmd:send2Server(uuid)
end

function TradeCaravanCommands:requestMail(uuid)
    TradeCaravanMailReadCmd.send2Server(uuid)
end

return TradeCaravanCommands