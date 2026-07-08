--pre decl
local Dprint = Dprint

--class
local WorldMineSelfRewardRankCommand = class("WorldMineSelfRewardRankCommand", LuaCommandBase)

--fields
WorldMineSelfRewardRankCommand.notice = nil

--functions
function WorldMineSelfRewardRankCommand:create(name, notice) --cmd|name,notice
    local ret = WorldMineSelfRewardRankCommand.new()
    ret:initWithName(name)
    ret.notice = notice

    Dprint("WorldMineSelfRewardRankCommand | create")
    return ret
end

function WorldMineSelfRewardRankCommand:handleReceive( dict )
    Dprint("WorldMineSelfRewardRankCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("WorldMineSelfRewardRankCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    -- dump(flag)
    -- dump(flag["reward"][1]["rewardContent"])

    CCSafeNotificationCenter:postNotification(self.notice, params)

    return true
end

return WorldMineSelfRewardRankCommand


