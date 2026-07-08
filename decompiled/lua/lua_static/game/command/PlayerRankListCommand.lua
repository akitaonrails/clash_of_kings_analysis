--@author: mm
--@date: 2016-12-14
--@desc: 领主战力排行喔

--pre decl
local print = print
local math = math
local loprint = function(...)
    print(...)
end

--class
local PlayerRankListCommand = class("PlayerRankListCommand", LuaCommandBase)

--const
local PLAYER_RANK = "server.rank"

--functions
function PlayerRankListCommand.create(callback)
    local ret = PlayerRankListCommand.new()
    ret:initWithName(PLAYER_RANK)
    ret.cmdCallback = callback
    -- loprint("PlayerRankListCommand | create")
    --ret.callback=func
    return ret
end

function PlayerRankListCommand:handleReceive( dict )
    -- loprint("PlayerRankListCommand: handleReceive")

    local arca = require("game.command.AllRankCommandAux")
    return arca:playerHandleReceive(self, dict, "serverRanking")
end

return PlayerRankListCommand

