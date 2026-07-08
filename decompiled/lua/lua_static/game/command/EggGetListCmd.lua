local EGG_GETLIST_INFO = "goldeggs.info"
local EGG_FLUSH_ALL = "goldeggs.flush"
local EggGetListCmd = class("EggGetListCmd", LuaCommandBase)
local MSG_GET_EGG_INFO = "MSG_GET_EGG_INFO"

function EggGetListCmd:create(refresh)
    local ret = EggGetListCmd.new()
    MyPrint("EggGetListCmd.create")
    if refresh == nil then 
        ret:initWithName(EGG_GETLIST_INFO)
    else
        ret:initWithName(EGG_FLUSH_ALL)
    end
    return ret
end

function EggGetListCmd:handleReceive(dict)
    if (dict:valueForKey("cmd"):getCString() ~= EGG_GETLIST_INFO and dict:valueForKey("cmd"):getCString() ~= EGG_FLUSH_ALL) then
        return false
    end
     MyPrint("EggGetListCmd:handleReceive")
    local tbl = dictToLuaTable(dict)
    dump(tbl,"EggGetListCmd")   
    EggController.getInstance():praseData(dict)
    if tbl.params.gold ~= nil then 
        GlobalDataCtr.setPlayerGold(tbl.params.gold)
    end
    GameController:call("getInstance"):call("removeWaitInterface")

    CCSafeNotificationCenter:postNotification(MSG_GET_EGG_INFO)
    return true
end
return EggGetListCmd