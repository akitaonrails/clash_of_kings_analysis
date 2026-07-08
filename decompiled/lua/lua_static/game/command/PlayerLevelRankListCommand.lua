--@author: mm
--@date: 2016-12-14

--pre decl
local print = print
local math = math
local loprint = function(...)
    -- print(...)
end

--class
local PlayerLevelRankListCommand = class("PlayerLevelRankListCommand", LuaCommandBase)

--const
local PLAYER_LEVEL_RANK = "level.rank"

--functions
function PlayerLevelRankListCommand.create(callback)
    local ret = PlayerLevelRankListCommand.new()
    ret:initWithName(PLAYER_LEVEL_RANK)
    ret.cmdCallback = callback
    loprint("PlayerLevelRankListCommand | create")
    --ret.callback=func
    return ret
end

function PlayerLevelRankListCommand:handleReceive( dict )
    loprint("PlayerLevelRankListCommand: handleReceive")

    local arca = require("game.command.AllRankCommandAux")
    return arca:playerHandleReceive(self, dict, "serverRanking")
end

return PlayerLevelRankListCommand

