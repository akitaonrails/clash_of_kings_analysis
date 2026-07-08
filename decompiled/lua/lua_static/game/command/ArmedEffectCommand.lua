local Dprint = Dprint

--class
local ArmedEffectCommand = class("ArmedEffectCommand", LuaCommandBase)

--fields
ArmedEffectCommand.callback = nil

--functions
function ArmedEffectCommand:create(name, type, callback) --cmd|func
    local ret = ArmedEffectCommand.new()
    ret:initWithName(name)
    ret.callback = callback
    ret:putParam("type",CCInteger:create(type))
    Dprint("ArmedEffectCommand | create")
    return ret
end

function ArmedEffectCommand:handleReceive( dict )
    Dprint("ArmedEffectCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("ArmedEffectCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    if self.callback ~= nil then
        self.callback(flag, params)
    end

    return true
end

return ArmedEffectCommand


