local KINGDOMWAR_RANK_COMMAND = "Get.FightOfKing.Info"
local NewKingdomRankCmd = class("NewKingdomRankCmd", LuaCommandBase)

function NewKingdomRankCmd.create()
	MyPrint("NewKingdomRankCmd.create ")
	local ret = NewKingdomRankCmd.new()
	ret:initWithName(KINGDOMWAR_RANK_COMMAND)
	return ret
end

function NewKingdomRankCmd:handleReceive(dict)
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "Get.FightOfKing.Info" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then 
		return true
	end
	if params:objectForKey("errorCode") ~= nil then 
		local errorCode = params:valueForKey("errorCode"):getCString()
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		MyPrint("NewKingdomRankCmd:handleReceive ... errorCode .." .. errorCode)
		return true
	end
	CCSafeNotificationCenter:call("postNotification", "refresh.kingdomwar.info", params)
	return true
end
return NewKingdomRankCmd