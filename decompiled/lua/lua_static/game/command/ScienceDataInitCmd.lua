local ScienceDataInitCmd = class("ScienceDataInitCmd", LuaCommandBase)
local MSG_SCIENCE_DATA_REFRESH = "msg.science.data.refresh"

function ScienceDataInitCmd.create()
	local ret = ScienceDataInitCmd.new()
	ret:initWithName("science.data.init")
  	return ret
end

function ScienceDataInitCmd:handleReceive(dict)
	MyPrint("ScienceDataInitCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "science.data.init" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ScienceDataInitCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	local science = params:objectForKey("science")
	local scienceInfo = GlobalData:call("shared"):getProperty("scienceInfo")
	scienceInfo:call("initSelf")
	if (science) then
		scienceInfo:call("initScienceState", science)
		CCSafeNotificationCenter:postNotification(MSG_SCIENCE_DATA_REFRESH)
	end

	local alScienceArr = params:objectForKey("allianceScience")
	if (alScienceArr) then
		ScienceController:call("initAllianceScienceData", alScienceArr)
	end

	return true
end

return ScienceDataInitCmd