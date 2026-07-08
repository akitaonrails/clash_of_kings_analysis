local APPLY_ALLIANCE = "al.apply"

local ApplyAllianceCommand = class("ApplyAllianceCommand", LuaCommandBase)

function ApplyAllianceCommand.create(allianceId,callback)
  local ret = ApplyAllianceCommand.new()
  ret:initWithName(APPLY_ALLIANCE)
  ret:putParam("allianceId", CCString:create(allianceId))
  ret.cmdCallback = callback
  MyPrint("ttr")
  return ret
end

function ApplyAllianceCommand:handleReceive( dict )
	MyPrint("ApplyAllianceCommand:handleReceive")

	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= APPLY_ALLIANCE then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end

	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		if(errorCode == "EE000000") then

		else
			if (params:objectForKey("name") and errorCode == "115463") then
				CCCommonUtilsForLua:call("flyText", getLang(errorCode), params:valueForKey("name"))
			else
				if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
					MyPrint("errorCode",errorCode)
					CCCommonUtilsForLua:call("flyText", getLang(errorCode))
				end
			end
		end
	else
		local allianceDic = params:objectForKey("alliance")
		if(allianceDic) then
			GlobalData:call("shared"):getProperty("playerInfo"):getProperty("allianceInfo"):call("updateAllianceInfo", allianceDic)
			GlobalData:call("shared"):getProperty("playerInfo"):call("setAllianceId",GlobalData:call("shared"):getProperty("playerInfo"):getProperty("allianceInfo"):getProperty("uid"))
            PlayerInfoController:setAllianceId(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("allianceInfo"):getProperty("uid"))
			AllianceDutyController:call("getInstance"):call("InitOfficerInfo", allianceDic)
			MyPrint("apply-",allianceDic)
		end
		--local it = AllianceManager:call("getInstance"):call("getAllianceWithId",self.m_allianceId)
		--MyPrint("apply++",it)
		--it.join = params:valueForKey("join");
		--if(not it.join) then
	--		it.isApplied = true
	--	else
	--		if(allianceDic) then
	--			AllianceManager:call("getInstance"):call("removeAlliance",self.m_allianceId)
	--		end
	--	end
		--if(it ~= AllianceManager:call("getInstance").allianceList.end()) then
		--	it.second.join = 
		

		self.cmdCallback(params)	
	end
	GameController:call("getInstance"):call("removeWaitInterface")
	return true
end

return ApplyAllianceCommand
