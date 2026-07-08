local TrainSoldierImmediatelyCmd = class("TrainSoldierImmediatelyCmd", LuaCommandBase)
local TRAIN_WITH_GOLD_COMMAND = "army.cd"
local MSG_COLLECT_SOLDIER_ADD_POWER = "msg_collect_soldier_add_power"
local ARMY_NUM_CHANGE = "armyNumChange"
local MSG_UPDATE_ARMY_DATA = "msg_update_army_data"
local MSG_QUICK_TROOPS_HARVEST = "msg_quick_troops_harvest"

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


	CCSafeNotificationCenter:postNotification("train.soldier.immediately")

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
		-- --收兵
		-- local addPower = 0
		-- local armylist = GlobalData:call("shared"):getProperty("armyList") 
		-- if armylist[self.m_armyId] == nil then return end
		-- local power = armylist[self.m_armyId]:getProperty("power")
		-- addPower = self.m_num * power
		-- addPower = math.max(addPower,0)
		-- dump(addPower,"hanxiao addPower is")

		-- local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		-- local armyPower = playerInfo:getProperty("armyPower")
		-- playerInfo:setProperty("armyPower", armyPower + addPower)
		-- playerInfo:setProperty("addPower", addPower)
		-- local armyInfo = armylist[self.m_armyId]


		-- CCSafeNotificationCenter:postNotification(MSG_COLLECT_SOLDIER_ADD_POWER)


		-- local free = params:valueForKey("free"):intValue()
		-- armyInfo:setProperty("free", free)
		-- armyInfo:setProperty("finishTime", 0)

		-- CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)
		-- CCSafeNotificationCenter:postNotification(MSG_UPDATE_ARMY_DATA)
		--收兵
		local armylist = GlobalData:call("shared"):getProperty("armyList") 
		if armylist[self.m_armyId] == nil then return end

		local armyInfo = armylist[self.m_armyId]
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		CCSafeNotificationCenter:postNotification(MSG_COLLECT_SOLDIER_ADD_POWER)

		local atkPowerControl = require('game.AtkPowerController'):getInstance()
		local oldAllArmysPower = 0
		if PowerCtrl:isOpenPushNewPower() then
			oldAllArmysPower = atkPowerControl:getAllArmsPower()
		end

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
			local armyId = tonumber(armylist[self.m_armyId]:getProperty("armyId"))
			local index = math.floor(armyId/100)-1070 + 200

			--dump(index,"hanxiao index in cmd is")
			CCLoadSprite:call("doResourceByCommonIndex", index, true)

			CCCommonUtilsForLua:call("flyHint", icon, getLang("103673"), getLang("103674", name))
			CCLoadSprite:call("doResourceByCommonIndex", index, false)
		else
			CCCommonUtilsForLua:call("flyHint", icon, getLang("103673"), getLang("103674", name))
		end

		CCSafeNotificationCenter:postNotification(MSG_QUICK_TROOPS_HARVEST)

		playerInfo:setProperty("addPower", 0)

		--金币加速造兵完成回调
		if PowerCtrl:isOpenPushNewPower() then
			local newAllArmysPower = atkPowerControl:getAllArmsPower()
			local subPower = newAllArmysPower - oldAllArmysPower
			PowerCtrl:getInstance():showPowerAni(nil, subPower, nil, "59960804")
			-- PowerCtrl:updateTotalPowerByChangedPower(subPower)
			-- PowerCtrl:updateAllArmsPowerByChangedPower(subPower)
		end
	end
end

return TrainSoldierImmediatelyCmd
