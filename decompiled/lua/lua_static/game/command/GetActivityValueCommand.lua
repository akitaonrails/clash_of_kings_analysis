GetActivityValueCommand = class("GetActivityValueCommand", LuaCommandBase)

function GetActivityValueCommand.create( keys, version )
	MyPrint("GetActivityValueCommand.create ", keys, version)
	local ret = GetActivityValueCommand.new()
	ret:initWithName("get.activity.value")
	ret:putParam("keys",CCString:create(keys))
	if nil ~= version then
		ret:putParam("version", CCString:create(version))
	end
	return ret
end

function GetActivityValueCommand:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "get.activity.value" then
		return false
	end
	MyPrint("GetActivityValueCommand:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("OpenLeftCityCmd nil == params")
		return true
	end
	local tbl = dictToLuaTable(params)
	if nil ~= tbl["errorCode"] then
		MyPrint("OpenLeftCityCmd:handleReceive ... errorCode .. " .. tbl["errorCode"])
		return true
	end

	LuaActivityController.getInstance():onGetServerActValue(tbl)

	return true
end