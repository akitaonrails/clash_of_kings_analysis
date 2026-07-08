local FortStartUseGoldCommand = class("FortStartUseGoldCommand",LuaCommandBase)

local FORT_START_COMMAND = "fort.build"
local FORT_END_COMMAND = "fort.build.done"
local FORT_START_USE_GOLD_COMMAND = "fort.cd"
local FORT_DISMISS_COMMAND = "fort.destory"
local FORT_CANCEL_COMMAND = "fort.cancel"

local trainSoldierController = require("game.productionSoldier.ProductionSoldierController")


function FortStartUseGoldCommand.create(itemId,num,max, multySpeedType, items)
	local ret = FortStartUseGoldCommand.new()
	ret:initWithName(FORT_START_USE_GOLD_COMMAND)
	ret:putParam("id",CCString:create(itemId))
	ret:putParam("num",CCInteger:create(num))
	ret:putParam("multySpeedType",CCInteger:create(multySpeedType))
	if max == nil then max = 0 end
	if max == 1 then
		ret:putParam("max",CCInteger:create(max))
	end
	ret:putParam("gold",CCBool:create(useGold))
    ret:putParam("items", CCString:create(items))
    
    ret.m_armyId = itemId
	return ret
end

function FortStartUseGoldCommand:handleReceive( dict )
	MyPrint("hanxiao FortStartUseGoldCommand:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= FORT_START_USE_GOLD_COMMAND then
		return false
	end
	
	local params = dict:objectForKey("params")
	if params == nil then
		return false
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("FortStartUseGoldCommand:handleReceive ... errorCode .. " .. errorCode)
		--if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		--end

		return false
	end

	--local resItemMap = ArmyController:call("getInstance"):call("getHospitleNeedResMap")
	local resItemMap = trainSoldierController:getHospitleNeedResMap()

	for k,v in pairs(resItemMap) do
		if k > 100 then
			local tInfo = ToolController:call("getToolInfoForLua", k)
			tInfo:call("setCNT", tInfo:call("getCNT") - math.ceil(v))
		end
	end

	trainSoldierController:clearHospitleNeedResMap()
	--local t = dictToLuaTable(params)

	self:parseResult(params)

	local queue = params:objectForKey("queue")
	QueueController:call("addQueueInfo", queue)

	CCSafeNotificationCenter:postNotification("train.fort.immediately")
	CCSafeNotificationCenter:postNotification(ARMY_NUM_CHANGE)
	CCSafeNotificationCenter:postNotification(MSG_TROOPS_CHANGE)
	CCSafeNotificationCenter:postNotification(MSG_QUICK_TROOPS_HARVEST)
	--CCSafeNotificationCenter:postNotification(MSG_UPDATE_ARMY_DATA)

	return true
end

function FortStartUseGoldCommand:parseResult(params)
	if (params:objectForKey("gold")) then
		local tmpInt = params:objectForKey("gold"):intValue()
		UIComponent:call("updateGold", tmpInt)
	end

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	resourceInfo:call("setResourceData", params)
end

return FortStartUseGoldCommand
