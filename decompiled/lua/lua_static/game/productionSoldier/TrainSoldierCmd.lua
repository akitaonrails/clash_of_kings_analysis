local TrainSoldierCmd = class("TrainSoldierCmd", LuaCommandBase)
local TRAIN_SOLDIER = "army.add"
local MSG_UPDATE_ARMY_DATA = "msg_update_army_data"
local ARMY_NUM_CHANGE = "armyNumChange"

function TrainSoldierCmd.create(itemId, num, useGold)
  local ret = TrainSoldierCmd.new()
  ret:initWithName(TRAIN_SOLDIER)
  ret:putParam("id", CCString:create(itemId))
  ret:putParam("num", CCInteger:create(num))
  ret:putParam("gold", CCBool:create(useGold))

  ret.m_armyId = itemId
  ret.m_num = num
  ret.m_useGlod = useGold

  return ret
end

function TrainSoldierCmd:handleReceive( dict )
	MyPrint(" hanxiao TrainSoldierCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= TRAIN_SOLDIER then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("TrainSoldierCmd:handleReceive ... errorCode .. " .. errorCode)
		if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		end

		return true
	end

	local t = dictToLuaTable(params)
	dump(t, "TrainSoldierCmd params")
	
	self:parseResult(params)

	params:setObject(CCString:create(tostring(self.m_num)), "train")

	local armyList = GlobalData:call("shared"):getProperty("armyList")
	local armyInfo = armyList[self.m_armyId]
	armyInfo:call("setFinishiTime", params)

	local queue = params:objectForKey("queue")
	QueueController:call("addQueueInfo", queue)

	--同步兵种训练数量
	--glory6manager:syncArmyTrain(self.m_armyId, self.m_num)

	local aInfo = GlobalData:call("getArmyInfoById", self.m_armyId)
	if aInfo then
		aInfo:setProperty("train", self.m_num)
	end

	CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)
	CCSafeNotificationCenter:postNotification(MSG_UPDATE_ARMY_DATA)
	CCSafeNotificationCenter:postNotification(MSG_QUICK_TROOPS_HARVEST)
	return true
end

function TrainSoldierCmd:parseResult(params)
	if (params:objectForKey("gold")) then
		local tmpInt = params:objectForKey("gold"):intValue()
		UIComponent:call("updateGold", tmpInt)
	end

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	resourceInfo:call("setResourceData", params)
end

return TrainSoldierCmd
