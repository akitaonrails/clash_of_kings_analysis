--[[
    EpochGetRewardCommand

    纪元领奖命令: era.reward
    params:
        (String) id 领奖纪元id
    return:
        (String) id 当前纪元id
        ISFSArray rewardArray 领取得到的奖励
]]

local EpochGetRewardCommand = class("EpochGetRewardCommand", LuaCommandBase)

function EpochGetRewardCommand.create(epochId)
    local cmd = EpochGetRewardCommand.new()
    cmd:initWithName("era.reward")
    cmd:putParam("id", CCString:create(epochId))
	return cmd
end

function EpochGetRewardCommand:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    require("game.Epoch.EpochController").getInstance():updateEpochRewardStatus(params.id)

    local rwdArr = luaToArray(params.rewardArray)
    PortActController:call("flyReward", rwdArr, false)
    local rwdInfo = RewardController:call("retReward", rwdArr)
    CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	return true
end

return EpochGetRewardCommand