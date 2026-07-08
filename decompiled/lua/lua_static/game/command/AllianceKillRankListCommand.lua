--@author: mm
--@date: 2016-12-14

--pre decl
local print = print
local math = math
local loprint = function(...)
    -- print(...)
end

--class
local AllianceKillRankListCommand = class("AllianceKillRankListCommand", LuaCommandBase)

--const
local ALLIANCE_KILL_RANK = "kill.al.rank"

--functions
function AllianceKillRankListCommand.create(callback)
    local ret = AllianceKillRankListCommand.new()
    ret:initWithName(ALLIANCE_KILL_RANK)
    ret.cmdCallback = callback
    loprint("AllianceKillRankListCommand | create")
    --ret.callback=func
    return ret
end

function AllianceKillRankListCommand:handleReceive( dict )
    loprint("AllianceKillRankListCommand: handleReceive")

    local arca = require("game.command.AllRankCommandAux")
    return arca:allianceHandleReceive(self, dict, "allianceRanking")
end

return AllianceKillRankListCommand


