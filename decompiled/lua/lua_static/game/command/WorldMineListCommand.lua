--@author: mm
--@date: 2017-01-05

--pre decl
local Dprint = Dprint

--const
local WORLD_MINE_LIST_COMMAND = "neutral.worldinfo.list"

--class
local WorldMineListCommand = class("WorldMineListCommand", LuaCommandBase)

--fields
WorldMineListCommand.callback = nil

--functions
function WorldMineListCommand:create(callback) --cmd|func(but it's not used now)
    local ret = WorldMineListCommand.new()
    ret:initWithName(WORLD_MINE_LIST_COMMAND)
    ret.callback = callback

    Dprint("WorldMineListCommand | create")
    return ret
end

function WorldMineListCommand:handleReceive( dict )
    Dprint("WorldMineListCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("WorldMineListCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    -- dump(flag)

    if self.callback ~= nil then
        self.callback(flag)
    end

    return true
end

return WorldMineListCommand


