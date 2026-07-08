local DeviceAccountHideCmd = class("DeviceAccountHideCmd", LuaCommandBase)

function DeviceAccountHideCmd.create(opUid, callback)
  local ret = DeviceAccountHideCmd.new()
  ret:initWithName("device.bind.hide")
  ret:putParam("opUid",CCString:create(opUid))
  ret.callback = callback
  return ret
end

function DeviceAccountHideCmd:handleReceive( dict )
	MyPrint("DeviceAccountHideCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "device.bind.hide" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DeviceAccountHideCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local t = dictToLuaTable(dict)
	dump(t, "DeviceAccountHideCmd params")

	require("game.deviceAccount.DeviceAccountManager").initDeviceAccountInfo(t)


	if self.callback then self.callback() end

	return true
end

return DeviceAccountHideCmd