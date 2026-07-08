local DeviceAccountInfoCmd = class("DeviceAccountInfoCmd", LuaCommandBase)

function DeviceAccountInfoCmd.create(callback)
  local ret = DeviceAccountInfoCmd.new()
  ret:initWithName("device.bind.info")
  ret.callback = callback
  return ret
end

function DeviceAccountInfoCmd:handleReceive( dict )
	MyPrint("DeviceAccountInfoCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "device.bind.info" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DeviceAccountInfoCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local t = dictToLuaTable(dict)
	dump(t, "DeviceAccountInfoCmd params")
	
	require("game.deviceAccount.DeviceAccountManager").initDeviceAccountInfo(t)

	if self.callback then self.callback() end

	return true
end

return DeviceAccountInfoCmd