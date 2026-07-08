local Dprint =Dprint

local KingsGiftGetInfoCommand =class("KingsGiftGetInfoCommand",LuaCommandBase)

KingsGiftGetInfoCommand.callback =nil

function KingsGiftGetInfoCommand:create(serverId)
    local ret =KingsGiftGetInfoCommand.new()
    ret:initWithName("Get.King.Present.Info")
    ret:putParam("serverId", CCInteger:create(serverId))
    ret:putParam("uid",CCString:create(GlobalData:call("getPlayerInfo"):getProperty("uid")))
    Dprint("KingsGiftGetInfoCommand | create")
    return ret
end

function KingsGiftGetInfoCommand:handleReceive( dict )
    Dprint("KingsGiftGetInfoCommand: handleReceive")

    local flag,params =self:parseMsg(dict)
    Dprint("KingsGiftGetInfoCommand:handleReceive | parse flag=", flag)
    if type(flag) == "boolean" then
        return flag
    end

    postNotification("MsgKingsGiftGetInfoCommand", params)

    return true
end

return KingsGiftGetInfoCommand