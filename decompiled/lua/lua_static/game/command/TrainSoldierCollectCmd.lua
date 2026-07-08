local TrainSoldierCollectCmd = class("TrainSoldierCollectCmd", LuaCommandBase)
local TRAIN_SOLDIER_COLLECT = "army.complete"

function TrainSoldierCollectCmd.create(armyId, uuid, buildingKey)
  local ret = TrainSoldierCollectCmd.new()
  ret:initWithName(TRAIN_SOLDIER_COLLECT)
  ret:putParam("id", CCString:create(armyId))
  ret:putParam("uuid", CCString:create(uuid))

  ret.m_armyId = itemId
  ret.m_buildingKey = buildingKey

  return ret
end

function TrainSoldierCollectCmd:handleReceive( dict )
	MyPrint("TrainSoldierCollectCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= TRAIN_SOLDIER_COLLECT then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("TrainSoldierCollectCmd:handleReceive ... errorCode .. " .. errorCode)
		if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		end
		--如果失败，把加的减回去
		local armyPower = playerInfo:getProperty("armyPower")
		local addPower = playerInfo:getProperty("addPower")
		playerInfo:setProperty("armyPower", armyPower - addPower)
	else	
		local t = dictToLuaTable(params)
		dump(t, "TrainSoldierCollectCmd params")

		local armylist = GlobalData:call("shared"):getProperty("armyList") 
		if armylist[self.m_armyId] == nil then return true end

		local armyInfo = armylist[self.m_armyId]
		local free = params:valueForKey("free"):intValue()
		armyInfo:setProperty("free", free)
		armyInfo:setProperty("finishTime", 0)

		CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)
		CCSafeNotificationCenter:postNotification(MSG_UPDATE_ARMY_DATA)

		local armylist = GlobalData:call("shared"):getProperty("armyList")
		local armyInfo = armylist[self.m_armyId]
		local armyId = armyInfo:getProperty("armyId") 

		local tempArmyInfo = armylist[armyId]
		if (tempArmyInfo == nil or (tempArmyInfo and tempArmyInfo:getProperty("armyId") == "")) then
			return true
		end

		local icon = tempArmyInfo:call("getBodyIcon")
		local name = tempArmyInfo:call("getName")

		if (not CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(icon)) then
			local armylist = GlobalData:call("shared"):getProperty("armyList")
			local armyInfo = armylist[self.m_armyId]
			local armyId = tonumber(armyInfo:getProperty("armyId"))
			local index = math.floor(armyId / 100) - 1070 + 200
			CCLoadSprite:call("doResourceByCommonIndex", index, true)
			CCCommonUtilsForLua:call("flyHint", icon, getLang("103673"), getLang("103674", name))
			CCLoadSprite:call("doResourceByCommonIndex", index, false)
		else
			CCCommonUtilsForLua:call("flyHint", getLang("103673"), getLang("103674", name))
		end

		CCSafeNotificationCenter:postNotification(MSG_QUICK_TROOPS_HARVEST)
		
	end
	
	playerInfo:setProperty("addPower", 0)
	
	return true
end

return TrainSoldierCollectCmd
