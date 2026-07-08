--@author: mm
--@date: 2016-12-14

--pre decl
local print = print
local math = math
local loprint = function(...)
    -- print(...)
end

--class
local ArmedRankListCommand = class("ArmedRankListCommand", LuaCommandBase)

--const
local PLAYER_MILITARY_RANK = "military.ranking"

--functions
function ArmedRankListCommand.create(callback)
    local ret = ArmedRankListCommand.new()
    ret:initWithName(PLAYER_MILITARY_RANK)
    ret.cmdCallback = callback
    loprint("ArmedRankListCommand | create")
    --ret.callback=func
    return ret
end

function ArmedRankListCommand:handleReceive( dict )
    loprint("ArmedRankListCommand: handleReceive")

    local arca = require("game.command.AllRankCommandAux")
    return arca:playerHandleReceive(self, dict, "playerArr")
end

return ArmedRankListCommand


