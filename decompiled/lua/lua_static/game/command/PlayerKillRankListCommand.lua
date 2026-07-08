--@author: mm
--@date: 2016-12-14

--pre decl
local print = print
local math = math
local loprint = function(...)
    -- print(...)
end

--class
local PlayerKillRankListCommand = class("PlayerKillRankListCommand", LuaCommandBase)

--const
local PLAYER_KILL_RANK = "kill.rank"

--functions
function PlayerKillRankListCommand.create(callback)
    local ret = PlayerKillRankListCommand.new()
    ret:initWithName(PLAYER_KILL_RANK)
    ret.cmdCallback = callback
    loprint("PlayerKillRankListCommand | create")
    --ret.callback=func
    return ret
end

function PlayerKillRankListCommand:handleReceive( dict )
    loprint("PlayerKillRankListCommand: handleReceive")

    local arca = require("game.command.AllRankCommandAux")
    return arca:playerHandleReceive(self, dict, "serverRanking")
end

return PlayerKillRankListCommand

