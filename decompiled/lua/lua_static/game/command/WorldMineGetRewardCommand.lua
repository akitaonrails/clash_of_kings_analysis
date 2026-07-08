--@author: mm
--@date: 2017.02.14

--pre decl
local Dprint = Dprint

--class
local WorldMineGetRewardCommand = class("WorldMineGetRewardCommand", LuaCommandBase)

--fields
WorldMineGetRewardCommand.notice = nil

--functions
function WorldMineGetRewardCommand:create(name, notice , rewardId) --cmd|name,notice
    local ret = WorldMineGetRewardCommand.new()
    ret:initWithName(name)
    ret.notice = notice
    ret:putParam("index", CCInteger:create(rewardId))

    Dprint("WorldMineGetRewardCommand | create")
    return ret
end

function WorldMineGetRewardCommand:handleReceive( dict )
    Dprint("WorldMineGetRewardCommand: handleReceive")

    local flag, params = self:parseMsg(dict)
    Dprint("WorldMineGetRewardCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    -- dump(flag)
    -- dump(flag["reward"][1]["rewardContent"])

    CCSafeNotificationCenter:postNotification(self.notice, params)

    return true
end

return WorldMineGetRewardCommand


