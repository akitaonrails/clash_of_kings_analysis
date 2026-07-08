
local PveGetBuffCmd = class("PveGetBuffCmd", LuaCommandBase)
function PveGetBuffCmd:create( levelIndex )--试炼命令
    local ret = PveGetBuffCmd.new()
    ret:initWithName("newGeneralChall.getBuffEffectView")
    ret:putParam("stage",CCInteger:create(levelIndex))--队伍id 
    return ret
end
function PveGetBuffCmd:handleReceive(dict)
    if (dict:valueForKey("cmd"):getCString() ~= "newGeneralChall.getBuffEffectView") then
        return false
    end

    local tmp = dictToLuaTable(dict)
    dump(tmp,"PveGetBuffCmd:handleReceive")
    if tmp.params.errorCode ~= nil then
       CCCommonUtilsForLua:call("flyText", getLang(tmp.params.errorCode))
       return 
    end 
    CCSafeNotificationCenter:postNotification("MsgSetBuffData",dict)
end

return PveGetBuffCmd