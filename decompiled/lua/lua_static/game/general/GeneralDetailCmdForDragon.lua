local GeneralDetailCmdForDragon = class("GeneralDetailCmdForDragon", LuaCommandBase)
function GeneralDetailCmdForDragon.create(dragonUuid)
    MyPrint("GeneralDetailCmdForDragon.create", dragonUuid)
    local ret = GeneralDetailCmdForDragon.new()
    ret:initWithName("property.dragon")
    ret:putParam("dragonUuid",CCString:create(dragonUuid))
    return ret
end

function GeneralDetailCmdForDragon:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    dump(flag, "GeneralDetailCmdForDragon:handleReceive | parse flag=")
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("refresh_general_detail_dragon", params)
    return true
end

return GeneralDetailCmdForDragon