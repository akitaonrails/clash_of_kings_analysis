local RecScienceAllianceCmd = class("RecScienceAllianceCmd", LuaCommandBase)

function RecScienceAllianceCmd.create(isuse, scienceId)
	local ret = RecScienceAllianceCmd.new()
	ret:initWithName("al.targetscience.set")
	ret:putParam("scienceId", CCString:create(scienceId))
	ret:putParam("isuse", CCInteger:create(isuse))
	ret.isuse = isuse
	ret.scienceId = scienceId
  	return ret
end

function RecScienceAllianceCmd:handleReceive(dict)
	MyPrint("RecScienceAllianceCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "al.targetscience.set" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("RecScienceAllianceCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	local sMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
	local scienceId = atoi(self.scienceId)
	if (sMap[scienceId]) then
		local scienceInfo = sMap[scienceId]
		if (self.isuse == 1) then
			scienceInfo:setProperty("isRecommended", true)
		else
			scienceInfo:setProperty("isRecommended", false)
		end

		local d = CCDictionary:create()
		d:setObject(CCInteger:create(self.isuse), "m_isuse")
		d:setObject(CCInteger:create(self.scienceId), "m_scienceId")
		CCSafeNotificationCenter:postNotification("msg.recommend.al.science", d)
	end

	return true
end

return RecScienceAllianceCmd