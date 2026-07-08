
local NicknameCmd = class("NicknameCmd", LuaCommandBase)
function NicknameCmd:create(type,uid,time,name)
	local ret = NicknameCmd.new()
    ret:initWithName("nickname.add")
    ret:putParam("tableId",CCString:create(type))
    ret:putParam("uid",CCString:create(uid))
    ret:putParam("time",CCString:create(time))
    ret.mTime = time
    ret.mName = name
    MyPrint("tableId  ",uid," time = ",time)
	return ret
end

function NicknameCmd:handleReceive(dict)
	if (dict:valueForKey("cmd"):getCString() ~= "nickname.add") then
        return false
    end
    local tbl = dictToLuaTable(dict)
    local params = dict:objectForKey("params")
    if params:objectForKey("errorCode") ~= nil then
        local pStr = params:valueForKey("errorCode"):getCString()
        CCCommonUtilsForLua:call("flyText",_lang(pStr))
    elseif tostring(tbl.params.success) == "1" then 
        CCCommonUtilsForLua:call("flyHint", "", "", _lang_1("165615",self.mName))
        local timeKey = self.mTime
        CCUserDefault:sharedUserDefault():setIntegerForKey(timeKey, 1)
        MyPrint("timeKey was flushed ",timeKey)
        CCSafeNotificationCenter:postNotification("mail.remove.nicknamebutton")
    end 
   	dump(tbl,"NicknameCmd")
end
return NicknameCmd

