local Glory6CureWeaknessCmd = class("Glory6CureWeaknessCmd", LuaCommandBase)

local CURE_WITH_NONE = 0
local CURE_WITH_TIME_GOLD = 1
local CURE_WITH_RES_GOLD = 2

function Glory6CureWeaknessCmd.create(armys, cureType)
	local ret = Glory6CureWeaknessCmd.new()
	MyPrint("armys, cureType", armys, cureType)
	ret:initWithName("weakness.heal")
	ret:putParam("armys", CCString:create(armys))
 	ret:putParam("type", CCInteger:create(cureType))
 	ret.armys = armys
	return ret
end

function Glory6CureWeaknessCmd:handleReceive( dict )
	MyPrint("Glory6CureWeaknessCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "weakness.heal" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("Glory6CureWeaknessCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local t = dictToLuaTable(dict)
	dump(t, "Glory6CureWeaknessCmd params")

	self:parseResult(params)


	local queue = params:objectForKey("queue")
	QueueController:call("addQueueInfo", queue)

	require("game.Glory6.Glory6Manager").syncWeakArmyByCure(self.armys)


	CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)
	CCSafeNotificationCenter:postNotification(MSG_TROOPS_CHANGE)
	CCSafeNotificationCenter:postNotification("glory6.close.cure")

	return true
end

function Glory6CureWeaknessCmd:parseResult(params)
	if (params:objectForKey("gold")) then
		local tmpInt = params:objectForKey("gold"):intValue()
		UIComponent:call("updateGold", tmpInt)
	end

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	resourceInfo:call("setResourceData", params)
end

return Glory6CureWeaknessCmd
