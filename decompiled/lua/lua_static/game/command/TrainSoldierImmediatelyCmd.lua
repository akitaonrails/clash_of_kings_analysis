local TrainSoldierImmediatelyCmd = class("TrainSoldierImmediatelyCmd", LuaCommandBase)
local TRAIN_WITH_GOLD_COMMAND = "army.cd"

local glory6manager = require("game.Glory6.Glory6Manager")

function TrainSoldierImmediatelyCmd.create(itemId, num, max, multySpeedType, items)
  local ret = TrainSoldierImmediatelyCmd.new()
  ret:initWithName(TRAIN_WITH_GOLD_COMMAND)
  ret:putParam("id", CCString:create(itemId))
  ret:putParam("num", CCInteger:create(num))
  ret:putParam("max", CCInteger:create(max))
  ret:putParam("complete", CCBool:create(true))
  ret:putParam("multySpeedType", CCInteger:create(multySpeedType))
  ret:putParam("items", CCString:create(items))

  ret.m_armyId = itemId
  ret.m_num = num

  return ret
end

function TrainSoldierImmediatelyCmd:handleReceive( dict )
	MyPrint("TrainSoldierImmediatelyCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= TRAIN_WITH_GOLD_COMMAND then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("TrainSoldierImmediatelyCmd:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return true
	end

	local t = dictToLuaTable(params)
	dump(t, "TrainSoldierImmediatelyCmd params")
	
	self:parseResult(params)
	self:parseTrainImmediately(params)
	

	CCSafeNotificationCenter:postNotification("glory.train.success.immediate")
	CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)
	
	CCSafeNotificationCenter:postNotification(MSG_UPDATE_ARMY_DATA)

	return true
end

function TrainSoldierImmediatelyCmd:parseResult(params)
	if (params:objectForKey("gold")) then
		local tmpInt = params:objectForKey("gold"):intValue()
		UIComponent:call("updateGold", tmpInt)
	end

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	resourceInfo:call("setResourceData", params)
end

function TrainSoldierImmediatelyCmd:parseTrainImmediately(params)
	if (params:objectForKey("free")) then
		--收兵
		local armylist = GlobalData:call("shared"):getProperty("armyList") 
		if armylist[self.m_armyId] == nil then return end

		local armyInfo = armylist[self.m_armyId]
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		CCSafeNotificationCenter:postNotification(MSG_COLLECT_SOLDIER_ADD_POWER)


		local free = params:valueForKey("free"):intValue()
		armyInfo:setProperty("free", free)
		armyInfo:setProperty("finishTime", 0)
		armyInfo:setProperty("train", 0)

		CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)
		CCSafeNotificationCenter:postNotification(MSG_UPDATE_ARMY_DATA)

		local icon = armyInfo:call("getBodyIcon")
		local name = armyInfo:call("getName")
		--MyPrint("TrainSoldierImmediatelyCmd icon", icon)
		if (not CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(icon)) then
			CCLoadSprite:call("loadDynamicResourceByName", "glory6")
			CCCommonUtilsForLua:call("flyHint", icon, getLang("103673"), getLang("103674", name))
		else
			CCCommonUtilsForLua:call("flyHint", icon, getLang("103673"), getLang("103674", name))
		end

		CCSafeNotificationCenter:postNotification(MSG_QUICK_TROOPS_HARVEST)
	end
end

return TrainSoldierImmediatelyCmd
