--@author: mm
--@date: 2016-12-14

--pre decl
local print = print
local math = math
local loprint = function(...)
    -- print(...)
end

--class
local PlayerBuildingRankListCommand = class("PlayerBuildingRankListCommand", LuaCommandBase)

--const
local PLAYER_BUILDING_RANK = "building.rank"

--functions
function PlayerBuildingRankListCommand.create(callback)
    local ret = PlayerBuildingRankListCommand.new()
    ret:initWithName(PLAYER_BUILDING_RANK)
    ret.cmdCallback = callback
    loprint("PlayerBuildingRankListCommand | create")
    --ret.callback=func
    return ret
end

function PlayerBuildingRankListCommand:handleReceive( dict )
    loprint("PlayerBuildingRankListCommand: handleReceive")

    local arca = require("game.command.AllRankCommandAux")
    return arca:playerHandleReceive(self, dict, "serverRanking")
end

return PlayerBuildingRankListCommand


