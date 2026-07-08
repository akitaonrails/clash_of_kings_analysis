--@author: mm
--@date: 2016-12-14

--pre decl
-- local print = print
-- local math = math
local loprint = function(...)
    -- print(...)
end

--class
local AllianceRankListCommand = class("AllianceRankListCommand", LuaCommandBase)

--const
local ALLIANCE_RANK = "alliance.rank"

--functions
function AllianceRankListCommand.create(callback)
    local ret = AllianceRankListCommand.new()
    ret:initWithName(ALLIANCE_RANK)
    ret.cmdCallback = callback
    loprint("AllianceRankListCommand | create")
    --ret.callback=func
    return ret
end

function AllianceRankListCommand:handleReceive( dict )
    loprint("AllianceRankListCommand: handleReceive")

    local arca = require("game.command.AllRankCommandAux")
    return arca:allianceHandleReceive(self, dict, "allianceRanking")
end

return AllianceRankListCommand


