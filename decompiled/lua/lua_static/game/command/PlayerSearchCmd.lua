local Dprint = Dprint

--class
local PlayerSearchCmd = class("PlayerSearchCmd", LuaCommandBase)


--functions
function PlayerSearchCmd.create(name, userName, item, heroid, skillid)
    Dprint('PlayerSearchCmd.create', name, userName, item, heroid, skillid)
    local ret = PlayerSearchCmd.new()
    ret:initWithName(name)
    ret:putParam("userName",CCString:create(userName))
    ret:putParam("item", CCString:create(item))
    if heroid and skillid then -- skillid不为空时，加spyType，表示英雄使用技能，与使用道具区分
        ret:putParam('spyType', CCString:create('1'))
        ret:putParam('generalId', CCInteger:create(heroid))
        ret:putParam('skillId', CCString:create(skillid))
    end
    Dprint("PlayerSearchCmd | create")
    return ret
end

function PlayerSearchCmd.createPetSkill(name, userName, spyType, petId, skillId)
    spyType = tostring(spyType)
    local ret = PlayerSearchCmd.new()
    ret:initWithName(name)
    ret:putParam("userName",CCString:create(userName))
    ret:putParam('spyType', CCString:create(spyType))
    ret:putParam('petId', CCString:create(petId))
    ret:putParam('skillId', CCString:create(skillId))
    Dprint("PlayerSearchCmd | create")
    return ret
end

function PlayerSearchCmd:handleReceive( dict )
    Dprint("PlayerSearchCmd: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("PlayerSearchCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    local tempTbl = dictToLuaTable(lili)
    if tempTbl then
        dump(tempTbl , "PlayerSearchCmd handleReceive tempTbl")
    end
    CCSafeNotificationCenter:postNotification("Player_Search_Result", params)
    Dprint("CCSafeNotificationCenter:postNotification(Player_Search_Result, params)" )
    return true
end

return PlayerSearchCmd
