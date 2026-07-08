local GeneralDetailCmdForHero = class("GeneralDetailCmdForHero", LuaCommandBase)
function GeneralDetailCmdForHero.create(heroId)
    MyPrint("GeneralDetailCmdForHero.create", heroId)
    local ret = GeneralDetailCmdForHero.new()
    ret:initWithName("property.hero")
    ret:putParam("heroId",CCInteger:create(tonumber(heroId)))
    return ret
end

function GeneralDetailCmdForHero:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    dump(flag, "GeneralDetailCmdForHero:handleReceive | parse flag=")
    if (type(flag) == "boolean") then
        return flag
    end
    
    CCSafeNotificationCenter:postNotification("refresh_general_detail_hero", params)
    return true
end

return GeneralDetailCmdForHero