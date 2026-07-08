
local QUEST_DATA = 53
local TO_NEW_SERVER_INFO = 2
local TO_NEW_SERVER_CLAIM = 56

local CMD_LUCKY_RETURN_SELECT = 'luckyReturn.select'
local CMD_LUCKY_RETURN_ACTIVATE = 'checkRegress.user'
local CMD_LUCKY_RETURN_INFO = 'kingReturn.info'
local CMD_LUCKY_RETURN_TRIGGER = 'trigger.activity'
local CMD_LUCKY_RETURN_REWARD = 'luckyreturn.rewarddata'
local CMD_LUCKY_RETURN_BUY_REWARD = 'luckyreturn.exchangereward'
local CMD_LUCKY_RETURN_OLDSERVER = 'luckyreturn.oldserverdata'
local CMD_LUCKY_RETURN_NEWSERVER = 'luckyreturn.newserverdata'
local CMD_LUCKY_RETUTN_BACK = 'luckyreturn.welcomeback'
local CMD_START_NEW_GAME = 'new_account'
local CMD_LUCKY_RETURN_CONLOGIN = "luckyreturn.conloginreward"
local CMD_LUCKY_RETURN_OFFLINE_REWARD = "luckyreturn.offlinereward"
local CMD_LUCKY_RETURN_OFFLINE_DATA = "luckyreturn.offlinedata"
local CMD_LUCKY_RETURN_WANT_ALLIANCE = "luckyreturn.wantjoinalliance"
--server 请求数据命令
local LuckyReturnCmd = class("LuckyReturnCmd", LuaCommandBase)
function LuckyReturnCmd:ctor (type)
	self.super.ctor(self, CMD_LUCKY_RETURN_SELECT)
	self:putParam('type', CCInteger:create(type))
	MyPrint('LuckyReturnCmd new', type)
	--self:putParam("groupId", CCString:create(groupId))
end

--[[
返回新老服判断：1老服 2:新服
--]]
function LuckyReturnCmd:handleReceive (dict)
	local cmdname = dict:valueForKey('cmd'):getCString()
	if cmdname ~= CMD_LUCKY_RETURN_SELECT then
		return false
	end
	local rawData = dictToLuaTable(dict)
	--dump(rawData, 'LuckyReturnCmd:handleReceive')
	GameController:call('getInstance'):call('removeWaitInterface')
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: LuckyReturnCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: LuckyReturnCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	params = dictToLuaTable(params)
	ToNewServerController.getInstance():onChooseRet(params)
	return true
end

--[[
checkRegress.user这个协议，是一个玩家是否是新服幸运回归玩家的协议，客户端给了服务器两个参数，一个token、一个oldUid，oldUid是去新服的玩家的老服uid，
token是服务器给客户端的一个秘钥。玩家在新服刚登陆的时候提供给服务器，服务器做了一个状态切换，成功返回success，失败返回fail
--]]
--server 请求数据命令
local LuckyReturnActivateCmd = class("LuckyReturnActivateCmd", LuaCommandBase)
function LuckyReturnActivateCmd:ctor (key, oldUid)
	self.super.ctor(self, CMD_LUCKY_RETURN_ACTIVATE)
	MyPrint('LuckyReturnActivateCmd new', key, oldUid)
	self:putParam('token', CCString:create(key))
	self:putParam('oldUid', CCString:create(oldUid))
	--self:putParam("groupId", CCString:create(groupId))
end

function LuckyReturnActivateCmd:handleReceive (dict)
	local cmdname = dict:valueForKey('cmd'):getCString()
	if cmdname ~= CMD_LUCKY_RETURN_ACTIVATE then
		return false
	end
	local rawData = dictToLuaTable(dict)
	--dump(rawData, 'LuckyReturnActivateCmd:handleReceive')
	GameController:call('getInstance'):call('removeWaitInterface')
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: LuckyReturnActivateCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: LuckyReturnActivateCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	ToNewServerController.getInstance():onActivateRet(params)
	return true
end

--[[
 "ToNewServerInfoCmd:handleReceive" = {
    "cmd"    = "kingReturn.info"
    "params" = {
        "addingTime" = "1541215593"
        "infoDic" = {
            "type" = 1
        }
        "success"    = "1"
    }
}
--]]
--server 请求数据命令
local ToNewServerInfoCmd = class("ToNewServerInfoCmd", LuaCommandBase)
function ToNewServerInfoCmd:ctor ()
	-- body
	self.super.ctor(self, CMD_LUCKY_RETURN_INFO)
	self:putParam("type", CCInteger:create(1))
	-- self:putParam("request_flag", CCString:create(tostring(NEWBIE_TASK_INFO)))
	MyPrint("ToNewServerInfoCmd new")
	--self:putParam("groupId", CCString:create(groupId))
end

function ToNewServerInfoCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_LUCKY_RETURN_INFO then
		return false
	end
	local rawData = dictToLuaTable(dict)
	--dump(rawData, 'ToNewServerInfoCmd:handleReceive')
	GameController:call("getInstance"):call("removeWaitInterface")
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: ToNewServerInfoCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: ToNewServerInfoCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	ToNewServerController.getInstance():refreshFromData(params)
	return true
end

--server 领任务奖励
local ToNewServerClaimCmd = class("ToNewServerClaimCmd", LuaCommandBase)

function ToNewServerClaimCmd:ctor (taskId)
	MyPrint("ToNewServerClaimCmd new", TO_NEW_SERVER_CLAIM, taskId)
	self.super.ctor(self, CMD_LUCKY_RETURN_TRIGGER)
	self:putParam("type", CCInteger:create(tonumber(TO_NEW_SERVER_CLAIM)))
	self:putParam("key_client_event_var1", CCInteger:create(tonumber(taskId)))
	MyPrint("ToNewServerClaimCmd new")
end


local KingReturnGetRewardState = class("KingReturnGetRewardState",LuaCommandBase)
function KingReturnGetRewardState:ctor()
	self.super.ctor(self,CMD_LUCKY_RETURN_REWARD)
end

function KingReturnGetRewardState:handleReceive( dict )
	local tbl, params = self:parseMsg(dict,true)
	if type(tbl) == "boolean" then
        return tbl
    end

	ToNewServerController.getInstance().discountCtl:setRewardState(dict)
	return true
end

local KingReturnBuyRewardCmd = class("KingReturnBuyRewardCmd",LuaCommandBase)
function KingReturnBuyRewardCmd:ctor(id)
	self.super.ctor(self,CMD_LUCKY_RETURN_BUY_REWARD)
	self:putParam("targetId",CCString:create(id))
end
function KingReturnBuyRewardCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict,true)
	if type(tbl) == "boolean" then
        return tbl
    end
	ToNewServerController.getInstance().discountCtl:setRewardState(dict)
	CCSafeNotificationCenter:postNotification("KingReturnLiBaoShowView:showLibaoResultView", params)
	return true
end

--留在老服的返还奖励内容
local KingReturnOldServerData = class("KingReturnOldServerData",LuaCommandBase)
function KingReturnOldServerData:ctor()
	self.super.ctor(self,CMD_LUCKY_RETURN_OLDSERVER)
end
function KingReturnOldServerData:handleReceive( dict )
	local tbl, params = self:parseMsg(dict,true)
	if type(tbl) == "boolean" then
        return tbl
    end
	ToNewServerController.getInstance():setOldServerData(dict)
	return true
end

--去新服的返还奖励内容
local KingReturnNewServerData = class("KingReturnNewServerData",LuaCommandBase)
function KingReturnNewServerData:ctor()
	self.super.ctor(self,CMD_LUCKY_RETURN_NEWSERVER)
end
function KingReturnNewServerData:handleReceive( dict )
	local tbl, params = self:parseMsg(dict,true)
	if type(tbl) == "boolean" then
        return tbl
    end
	ToNewServerController.getInstance():setNewServerData(dict)
	return true
end


-- 新 获取登陆奖励信息
local ToNewServerGetDailyDataCmd = class("ToNewServerGetDailyDataCmd", LuaCommandBase)
function ToNewServerGetDailyDataCmd:ctor(  )
	MyPrint("ToNewServerGetDailyDataCmd:ctor~~~")
	self.super.ctor(self, "luckyreturn.dailydata")
	
end

function ToNewServerGetDailyDataCmd:handleReceive( dict )
	
	
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "luckyreturn.dailydata" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: ToNewServerGetDailyDataCmd:handleReceive nil == params")
		return true
	end
	local tbl = dictToLuaTable(params)
	--dump(tbl, "ToNewServerGetDailyDataCmd:handleReceive~~~")
	CCSafeNotificationCenter:postNotification("refersh_ToNewServer_login_bonus_data", params)
end

--新 获得登陆奖励
local ToNewServerGetDailyBonusCmd = class("ToNewServerGetDailyBonusCmd", LuaCommandBase)
function ToNewServerGetDailyBonusCmd:ctor( dayNum )
	MyPrint("ToNewServerGetDailyBonusCmd:ctor~~", dayNum)
	self.super.ctor(self, "luckyreturn.dailyfinish")
	self:putParam("dayNum", CCInteger:create(dayNum))
end

function ToNewServerGetDailyBonusCmd:handleReceive( dict )
	local tbl = dictToLuaTable(dict)
	--dump(tbl, "ToNewServerGetDailyBonusCmd:handleReceive~~~")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "luckyreturn.dailyfinish" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: ToNewServerGetDailyBonusCmd:handleReceive nil == params")
		return true
	end
	CCSafeNotificationCenter:postNotification("got_login_bonus", params)
end
-- 新 获得日常任务列表信息
local ToNewServerGetMissionDataCmd = class("ToNewServerGetMissionDataCmd",LuaCommandBase)
function ToNewServerGetMissionDataCmd:ctor(  )
	MyPrint("ToNewServerGetMissionDataCmd:ctor~~")
	self.super.ctor(self,"luckyreturn.taskdata")
end

function ToNewServerGetMissionDataCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
	CCSafeNotificationCenter:postNotification("refersh_mission_bonus_data", params)
end
-- 新 交付日常任务
local ToNewServerGetMissionBonusCmd = class("ToNewServerGetMissionBonusCmd", LuaCommandBase)
function ToNewServerGetMissionBonusCmd:ctor( taskId )
	MyPrint("ToNewServerGetMissionBonusCmd:ctor~~", taskId)
	self.super.ctor(self,"luckyreturn.taskfinish")
	self:putParam("taskId", CCString:create(taskId))
end

function ToNewServerGetMissionBonusCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

	if tbl.rewardArray then
		local rwdArr = luaToArray(tbl.rewardArray)
		PortActController:call("flyReward", rwdArr, false)
		local rwdInfo = RewardController:call("retReward", rwdArr)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end

	CCSafeNotificationCenter:postNotification("got_mission_bonus", params)
end


local ToNewServerGetMissionDataCmd_v2 = class("ToNewServerGetMissionDataCmd_v2",LuaCommandBase)
function ToNewServerGetMissionDataCmd_v2:ctor(  )
	MyPrint("ToNewServerGetMissionDataCmd_v2:ctor~~")
	self.super.ctor(self,"luckyreturn.taskdata")
end

function ToNewServerGetMissionDataCmd_v2:handleReceive( dict )
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
	CCSafeNotificationCenter:postNotification("refersh_mission_bonus_data", params)
end
-- 新 交付日常任务_v2
local ToNewServerGetMissionBonusCmd_v2 = class("ToNewServerGetMissionBonusCmd_v2", LuaCommandBase)
function ToNewServerGetMissionBonusCmd_v2:ctor( taskId )
	MyPrint("ToNewServerGetMissionBonusCmd_v2:ctor~~", taskId)
	self.super.ctor(self,"luckyreturn.taskfinish")
	self:putParam("taskId", CCString:create(taskId))
end

function ToNewServerGetMissionBonusCmd_v2:handleReceive( dict )
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

	if tbl.rewardArray then
		local rwdArr = luaToArray(tbl.rewardArray)
		PortActController:call("flyReward", rwdArr, false)
		local rwdInfo = RewardController:call("retReward", rwdArr)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end
	
	CCSafeNotificationCenter:postNotification("got_mission_bonus", params)
end

-- 新 获得战友任务列表信息
local ToNewServerGetFriendMissionDataCmd = class("ToNewServerGetFriendMissionDataCmd",LuaCommandBase)
function ToNewServerGetFriendMissionDataCmd:ctor( activityId )
	MyPrint("ToNewServerGetFriendMissionDataCmd:ctor~~")
	self.super.ctor(self,"festivalview.data2")
	-- self:putParam("index", CCString:create(index))
	self:putParam("activityId", CCString:create(activityId))
end

function ToNewServerGetFriendMissionDataCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
	CCSafeNotificationCenter:postNotification("refersh_friend_mission_bonus_data", params)
end

-- 新 交付战友任务
local ToNewServerGetFriendMissionBonusCmd = class("ToNewServerGetFriendMissionBonusCmd", LuaCommandBase)
function ToNewServerGetFriendMissionBonusCmd:ctor(activityId, taskId)
	MyPrint("ToNewServerGetFriendMissionBonusCmd:ctor~~", taskId)
	self.super.ctor(self,"festivalview.reward")
	self:putParam("activityId", CCString:create(activityId))
	self:putParam("taskId", CCString:create(taskId))
	self:putParam("rewardType", CCInteger:create(2))
end

function ToNewServerGetFriendMissionBonusCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
	CCSafeNotificationCenter:postNotification("got_friend_mission_bonus", params)
end

------------------
--幸运回归玩家登录后通知后台：我上线了，发送聊天祝贺吧，后台限制次数 （ps.后台应该知道玩家上线了才对）
local KingReturnSendMessage = class("KingReturnSendMessage",LuaCommandBase)
function KingReturnSendMessage:ctor()
	self.super.ctor(self,CMD_LUCKY_RETUTN_BACK)
end
function KingReturnSendMessage:handleReceive(dict)
	local tbl,params = self:parseMsg(dict,false)
	if type(tbl) == "boolean" then
        return tbl
	end
	return true
end

--开始新游戏
local KingReturnNewAccountCMD = class("KingReturnNewAccountCMD",LuaCommandBase)
function KingReturnNewAccountCMD:ctor(isOld)
	self.super.ctor(self,CMD_START_NEW_GAME)
	self:putParam("old",CCInteger:create(isOld))
	self:putParam("confirm",CCInteger:create(1))
end
function KingReturnNewAccountCMD:handleReceive(dict)
	local tbl,params = self:parseMsg(dict,true)
	if type(tbl) == "boolean" then
        return tbl
	end
	--如果fb是登录状态的token 要把它清掉
	if CCCommonUtilsForLua:call("fbIsLogin") == true then
		FBUtiliesInLua:call("fbLogout")
		cc.UserDefault:getInstance():setIntegerForKey("fun_build_main_level", 0)
	end
	cc.UserDefault:getInstance():setStringForKey("account_uuid", "")
	cc.UserDefault:getInstance():setStringForKey("server_id", "")
	cc.UserDefault:getInstance():setStringForKey("game_uid", "")
	cc.UserDefault:getInstance():setStringForKey("buildcode", "")
	if (CCCommonUtilsForLua:call("getIsUseDES")) then
		DESUserDefault:call("setValueForKey", "account_uuid", "")
		DESUserDefault:call("setValueForKey", "game_uid", "")
		DESUserDefault:call("setValueForKey", "buildcode", "")		
    end
	cc.UserDefault:getInstance():setStringForKey("account_ip", "")
	cc.UserDefault:getInstance():setStringForKey("account_zone", "")
	cc.UserDefault:getInstance():setIntegerForKey("account_port", 0)
	
	cc.UserDefault:getInstance():setBoolForKey("TASK_TIPS_ON", true)
	cc.UserDefault:getInstance():setStringForKey("Guide_Fake", "")
	cc.UserDefault:getInstance():setStringForKey("Equp_Guide", "")
	cc.UserDefault:getInstance():flush()
	CCDeviceForLua:call("cancelNotice", -1)
	require "game.command.UserCleanPostCmd"
	local cmd = UserCleanPostCmd.create()
	cmd:send()
    GameController:call("reloadGame")
	return true
end

--连续登陆7天奖励
local KingReturnConLoginReward = class("KingReturnConLoginReward",LuaCommandBase)
function KingReturnConLoginReward:ctor()
	self.super.ctor(self,CMD_LUCKY_RETURN_CONLOGIN)
end

function KingReturnConLoginReward:handleReceive( dict )
	local tbl, params = self:parseMsg(dict,true)
	if type(tbl) == "boolean" then
        return tbl
    end

	if tbl.rewardArray then
		local rwdArr = luaToArray(tbl.rewardArray)
		PortActController:call("flyReward", rwdArr, false)
		local rwdInfo = RewardController:call("retReward", rwdArr)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end
	
	CCSafeNotificationCenter:postNotification("kingReturnConloginReward")  
	
	return true
end

--离线登录领取奖励
local KingReturnOfflineReward = class("KingReturnOfflineReward",LuaCommandBase)
function KingReturnOfflineReward:ctor()
	self.super.ctor(self,CMD_LUCKY_RETURN_OFFLINE_REWARD)
end

function KingReturnOfflineReward:handleReceive( dict )
	local tbl, params = self:parseMsg(dict,true)
	if type(tbl) == "boolean" then
        return tbl
    end

	if tbl.rewardArray then
		local rwdArr = luaToArray(tbl.rewardArray)
		PortActController:call("flyReward", rwdArr, false)
		local rwdInfo = RewardController:call("retReward", rwdArr)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	end
	
	CCSafeNotificationCenter:postNotification("kingReturnOfflineReward")  
	return true
end

--离线登录数据
local KingReturnOfflineData = class("KingReturnOfflineData",LuaCommandBase)
function KingReturnOfflineData:ctor()
	self.super.ctor(self,CMD_LUCKY_RETURN_OFFLINE_DATA)
end

function KingReturnOfflineData:handleReceive( dict )
	local tbl, params = self:parseMsg(dict,true)
	if type(tbl) == "boolean" then return tbl end
	CCSafeNotificationCenter:postNotification("kingReturnOfflineData", params)  
	return true
end

--首次登陆向国家频道发送回归消息
local KingReturnWantAlliance = class("KingReturnWantAlliance",LuaCommandBase)
function KingReturnWantAlliance:ctor()
	self.super.ctor(self,CMD_LUCKY_RETURN_WANT_ALLIANCE)
end

function KingReturnWantAlliance:handleReceive( dict )
	local tbl, params = self:parseMsg(dict,true)
	if type(tbl) == "boolean" then return tbl end
	return true
end

function createCmd (type, param1, param2)
	if type == 'luckyReturn' then
		return LuckyReturnCmd.new(param1)
	elseif type == 'activate' then
		return LuckyReturnActivateCmd.new(param1.key, param1.oldUid)
	elseif type == 'info' then
		return ToNewServerInfoCmd.new(param1)
	elseif type == 'claim' then
		return ToNewServerClaimCmd.new(param1)
	elseif type == 'reward' then
		return KingReturnGetRewardState.new(param1)
	elseif type == 'buy' then
		return 	KingReturnBuyRewardCmd.new(param1)
	elseif type == 'old' then
		return KingReturnOldServerData.new(param1)
	elseif type == 'new' then
		return KingReturnNewServerData.new(param1)
	elseif type == "GetDailyData" then
		return ToNewServerGetDailyDataCmd.new()
	elseif type == "GetDailyBonus" then
		return ToNewServerGetDailyBonusCmd.new(param1)
	elseif type == "GetMissionData" then
		return ToNewServerGetMissionDataCmd.new()
	elseif type == "GetMissionBonus" then
		return ToNewServerGetMissionBonusCmd.new(param1)
	elseif type == "GetMissionData_v2" then
		return ToNewServerGetMissionDataCmd_v2.new()
	elseif type == "GetMissionBonus_v2" then
		return ToNewServerGetMissionBonusCmd_v2.new(param1)
	elseif type == 'message' then
		return KingReturnSendMessage.new(param1)
	elseif type == 'newAccount' then
		return KingReturnNewAccountCMD.new(param1)	
	elseif type == "GetFriendMissionData" then
		return ToNewServerGetFriendMissionDataCmd.new(param1)
	elseif type == "GetFriendMissionBonus" then
		return ToNewServerGetFriendMissionBonusCmd.new(param1, param2)
	elseif type == "GetConloginReward" then
		return KingReturnConLoginReward.new()
	elseif type == "GetOfflineReward" then
		return KingReturnOfflineReward.new()
	elseif type == "GetOfflineData" then
		return KingReturnOfflineData.new()
	elseif type == "wantAlliance" then
		return KingReturnWantAlliance.new()
	else
		MyPrint("createCmd Error: not cmdType", type)
	end
end

return createCmd

