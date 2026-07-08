local DeviceAccountImportCmd = class("DeviceAccountImportCmd", LuaCommandBase)

function DeviceAccountImportCmd.create(code, callback)
  local ret = DeviceAccountImportCmd.new()
  ret:initWithName("device.bind.import")
  ret:putParam("code",CCString:create(code))
  ret.callback = callback
  return ret
end

function DeviceAccountImportCmd:handleReceive( dict )
	MyPrint("DeviceAccountImportCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "device.bind.import" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DeviceAccountImportCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local t = dictToLuaTable(dict)
	dump(t, "DeviceAccountImportCmd params")

	require("game.deviceAccount.DeviceAccountManager").initDeviceAccountInfo(t)


	if self.callback then self.callback() end
	
	return true
end

return DeviceAccountImportCmd