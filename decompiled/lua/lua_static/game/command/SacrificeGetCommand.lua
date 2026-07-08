--@author: mm
--@date: 2016-12-26

--pre decl
local Dprint = Dprint
local GlobalData = GlobalData
local CCSafeNotificationCenter = CCSafeNotificationCenter

--const
local SACRIFICE_GET = "user.pray.info"

--class
local SacrificeGetCommand = class("SacrificeGetCommand", LuaCommandBase)

--fields

--functions
function SacrificeGetCommand:create(type, gold, num) --cmd|int,int,int
    local ret = SacrificeGetCommand.new()
    ret:initWithName(SACRIFICE_GET)

    Dprint("SacrificeGetCommand | create")
    return ret
end

function SacrificeGetCommand:handleReceive( dict )
    Dprint("SacrificeGetCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("SacrificeGetCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    local sacrificeInfo = GlobalData:call("shared"):getProperty("sacrificeInfo")
    sacrificeInfo:call("parse", params)
    CCSafeNotificationCenter:postNotification(SACRIFICE_GET, params)
    return true
end

return SacrificeGetCommand


