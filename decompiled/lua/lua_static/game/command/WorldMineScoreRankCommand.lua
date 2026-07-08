--@author: mm
--@date: 2017.02.13

--pre decl
local Dprint = Dprint

--class
local WorldMineScoreRankCommand = class("WorldMineScoreRankCommand", LuaCommandBase)

--fields
WorldMineScoreRankCommand.notice = nil

--functions
function WorldMineScoreRankCommand:create(name, notice) --cmd|name,notice
    local ret = WorldMineScoreRankCommand.new()
    ret:initWithName(name)
    ret.notice = notice

    Dprint("WorldMineScoreRankCommand | create")
    return ret
end

function WorldMineScoreRankCommand:handleReceive( dict )
    Dprint("WorldMineScoreRankCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("WorldMineScoreRankCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    CCSafeNotificationCenter:postNotification(self.notice, params)

    return true
end

return WorldMineScoreRankCommand


