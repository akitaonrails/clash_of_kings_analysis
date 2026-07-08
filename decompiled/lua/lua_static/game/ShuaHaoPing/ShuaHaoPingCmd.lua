local ShuaHaoPingCmd = class("ShuaHaoPingCmd", LuaCommandBase)

function ShuaHaoPingCmd.create(comment, type)
	MyPrint("ShuaHaoPingCmd.create", comment, type)
	local ret = ShuaHaoPingCmd.new()
    ret:initWithName("appcomment.submit")
    ret:putParam("comment", CCString:create(comment))
    ret:putParam("type", CCInteger:create(type))
    return ret
end

function ShuaHaoPingCmd:handleReceive( dict )
	
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "appcomment.submit" then
		return false
	end
	
	local flag, params = self:parseMsg(dict)
    Dprint("ShuaHaoPingCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

	CCSafeNotificationCenter:postNotification("COMMENT_FINISH",params)
	return true
end

return ShuaHaoPingCmd