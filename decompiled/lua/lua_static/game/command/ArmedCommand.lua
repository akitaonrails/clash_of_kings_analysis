--@author: mm
--@date: 2017-01-24

--pre decl
local Dprint = Dprint

--class
local ArmedCommand = class("ArmedCommand", LuaCommandBase)

--fields
ArmedCommand.callback = nil

--functions
function ArmedCommand:create(name, callback) --cmd|func
    local ret = ArmedCommand.new()
    ret:initWithName(name)
    ret.callback = callback

    Dprint("ArmedCommand | create")
    return ret
end

function ArmedCommand:handleReceive( dict )
    Dprint("ArmedCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("ArmedCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    if self.callback ~= nil then
        self.callback(flag, params)
    end

    return true
end

return ArmedCommand


