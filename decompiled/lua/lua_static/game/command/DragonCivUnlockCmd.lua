local DragonCivUnlockCmd = class("DragonCivUnlockCmd", LuaCommandBase)

function DragonCivUnlockCmd.create(dragonId)
  local ret = DragonCivUnlockCmd.new()
  ret:initWithName("petdragon.civilizedmake")
  ret:putParam("petDragonTableId", CCString:create(dragonId))
  ret.dragonId = dragonId
  return ret
end

function DragonCivUnlockCmd:handleReceive( dict )
	MyPrint("DragonCivUnlockCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "petdragon.civilizedmake" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonCivUnlockCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		CCSafeNotificationCenter:call("postNotification", "notify_DragonCivUnlockCmd_back", CCString:create(self.dragonId))
		return true
	end

	CCSafeNotificationCenter:call("postNotification", "notify_DragonCivUnlockCmd_back", CCString:create(self.dragonId))
	CCSafeNotificationCenter:postNotification("msg.DragonListNewView.refreshView")
	return true
end

return DragonCivUnlockCmd