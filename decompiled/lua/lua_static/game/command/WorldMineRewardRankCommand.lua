--@author: mm
--@date: 2017.02.14

--pre decl
local Dprint = Dprint

--class
local WorldMineRewardRankCommand = class("WorldMineRewardRankCommand", LuaCommandBase)

--fields
WorldMineRewardRankCommand.notice = nil

--functions
function WorldMineRewardRankCommand:create(name, notice) --cmd|name,notice
    local ret = WorldMineRewardRankCommand.new()
    ret:initWithName(name)
    ret.notice = notice

    Dprint("WorldMineRewardRankCommand | create")
    return ret
end

function WorldMineRewardRankCommand:handleReceive( dict )
    Dprint("WorldMineRewardRankCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("WorldMineRewardRankCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    -- dump(flag)
    -- dump(flag["reward"][1]["rewardContent"])

    CCSafeNotificationCenter:postNotification(self.notice, params)

    return true
end

return WorldMineRewardRankCommand


