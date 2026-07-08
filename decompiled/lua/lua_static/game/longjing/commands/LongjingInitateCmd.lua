local LongjingInitateCmd = class("LongjingInitateCmd", LuaCommandBase)

function LongjingInitateCmd.create(uuid, type)
	MyPrint("LongjingInitateCmd.create", uuid, type)
	local ret = LongjingInitateCmd.new()
    ret:initWithName("dragon_crystal.initate")
    ret:putParam("uuid", CCString:create(uuid))
    ret:putParam("type", CCInteger:create(type))
    return ret
end

function LongjingInitateCmd:handleReceive( dict )
	local tbl = dictToLuaTable(dict)
	dump(tbl, "LongjingInitateCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "dragon_crystal.initate" then
		return false
	end
	local flag, params = self:parseMsg(dict)
    Dprint("LongjingInitateCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

	CCSafeNotificationCenter:postNotification("LONGJING_INITATE", params)
	return true
end

return LongjingInitateCmd