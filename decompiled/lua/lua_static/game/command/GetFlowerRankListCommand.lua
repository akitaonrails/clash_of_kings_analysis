--@author: mm
--@date: 2016-12-14

--pre decl
local print = print
local math = math
local loprint = function(...)
    -- print(...)
end

local GLOBAL_RANK = "global.rank"
--class
local GetFlowerRankListCommand = class("GetFlowerRankListCommand", LuaCommandBase)

--const
local FLOWER_RANK = "flower.ranking"

--functions
function GetFlowerRankListCommand.create(callback)
    local ret = GetFlowerRankListCommand.new()
    ret:initWithName(FLOWER_RANK)
    ret.cmdCallback = callback
    loprint("GetFlowerRankListCommand | create")
    --ret.callback=func
    return ret
end

function GetFlowerRankListCommand:handleReceive( dict )
    loprint("GetFlowerRankListCommand: handleReceive")

    local arca = require("game.command.AllRankCommandAux")
    local temp = dictToLuaTable(dict)
    local params = dict:objectForKey("params")
    if params and params:objectForKey("rankGlobal") and params:objectForKey("flowerRanking") then
        if arca:globalHandleReceive(self, dict, "rankGlobal", true) and arca:playerHandleReceive(self, dict, "flowerRanking", true) then
            CCSafeNotificationCenter:postNotification(GLOBAL_RANK)
        end
    else
        return arca:playerHandleReceive(self, dict, "flowerRanking", true)
    end
end

return GetFlowerRankListCommand


