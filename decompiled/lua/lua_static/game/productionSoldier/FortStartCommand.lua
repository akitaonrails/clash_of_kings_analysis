local FortStartCommand = class("FortStartCommand",LuaCommandBase)

local FORT_START_COMMAND = "fort.build"
local FORT_END_COMMAND = "fort.build.done"
local FORT_START_USE_GOLD_COMMAND = "fort.cd"
local FORT_DISMISS_COMMAND = "fort.destory"
local FORT_CANCEL_COMMAND = "fort.cancel"

function FortStartCommand.create(itemId,num,useGold)
	local ret = FortStartCommand.new()
	ret:initWithName(FORT_START_COMMAND)
	ret:putParam("id",CCString:create(itemId))
	ret:putParam("num",CCInteger:create(num))
	ret:putParam("gold",CCBool:create(useGold))
    
    ret.m_armyId = itemId
    ret.m_num = num
    ret.m_useGlod = useGold	

	return ret
end

function FortStartCommand:handleReceive(dict)
	local cmdName = dict:valueForKey("cmd"):getCString()
	if cmdName ~= FORT_START_COMMAND then
		return false
	end

	local params = dict:objectForKey("params")
	if params == nil then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("FortStartCommand:handleReceive ... errorCode .. " .. errorCode)
		if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		end

		return true
	end
	local t = dictToLuaTable(params)
	dump(t, "FortStartCommand hanxiao params")
	
	self:parseResult(params)

	params:setObject(CCString:create(tostring(self.m_num)), "train")

	local fortList = GlobalData:call("shared"):getProperty("fortList")
	local fortInfo = fortList[self.m_armyId]
	fortInfo:call("setFinishiTime", params)

	local queue = params:objectForKey("queue")
	QueueController:call("addQueueInfo", queue)

	local aInfo = GlobalData:call("getArmyFortInfoById", self.m_armyId)
	if aInfo then
		aInfo:setProperty("train", self.m_num)
	end

	return true
end

function FortStartCommand:parseResult(params)
	if (params:objectForKey("gold")) then
		local tmpInt = params:objectForKey("gold"):intValue()
		UIComponent:call("updateGold", tmpInt)
	end

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	resourceInfo:call("setResourceData", params)
end

return FortStartCommand