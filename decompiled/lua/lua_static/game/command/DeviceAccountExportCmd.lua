local DeviceAccountExportCmd = class("DeviceAccountExportCmd", LuaCommandBase)

function DeviceAccountExportCmd.create(opUid, callback)
  local ret = DeviceAccountExportCmd.new()
  ret:initWithName("device.bind.export")
  ret:putParam("opUid",CCString:create(opUid))
  ret.callback = callback
  return ret
end

function DeviceAccountExportCmd:handleReceive( dict )
	MyPrint("DeviceAccountExportCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "device.bind.export" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DeviceAccountExportCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local t = dictToLuaTable(dict)
	dump(t, "DeviceAccountExportCmd params")
	
	require("game.deviceAccount.DeviceAccountManager").initCodeInfo(t)

	if self.callback then self.callback() end

	return true
end

return DeviceAccountExportCmd