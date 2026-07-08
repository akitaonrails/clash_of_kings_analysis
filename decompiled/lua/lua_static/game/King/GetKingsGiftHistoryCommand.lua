local Dprint =Dprint

local GetKingsGiftHistoryCommand =class("GetKingsGiftHistoryCommand",LuaCommandBase)

GetKingsGiftHistoryCommand.callback =nil

function GetKingsGiftHistoryCommand:create()
    local ret =GetKingsGiftHistoryCommand.new()
    ret:initWithName("Get.King.Present.Record")
    ret:putParam("page", CCInteger:create(1))

    Dprint("GetKingsGiftHistoryCommand | create")
    return ret
end

function GetKingsGiftHistoryCommand:handleReceive( dict )
    Dprint("GetKingsGiftHistoryCommand: handleReceive")

    local flag,params =self:parseMsg(dict)
    Dprint("GetKingsGiftHistoryCommand:handleReceive | parse flag=", flag)
    if type(flag) == "boolean" then
        return flag
    end

    postNotification("MsgGetKingsGiftHistoryCommand", params)
    return true
end

return GetKingsGiftHistoryCommand