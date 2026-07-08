--pre decl
local print = print
local math = math
local loprint = function(...)
    -- print(...)
end

--class
local GetFlowerHideNameCommand = class("GetFlowerHideNameCommand", LuaCommandBase)

--const
local FLOWER_HIDE = "flower.hideking"

--functions
function GetFlowerHideNameCommand.create(callback)
    local ret = GetFlowerHideNameCommand.new()
    ret:initWithName(FLOWER_HIDE)
    return ret
end

function GetFlowerHideNameCommand:handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("flower_hideking",params)
    return true
end

return GetFlowerHideNameCommand


