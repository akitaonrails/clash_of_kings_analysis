--[[
    王者之路2021 - 领取奖励
        协议名：
        发送：
            type  (int) 类型，0=王者之路，1=进阶之路
            index (int) 里程碑index
        返回：
            success    是否成功
            rewardArr  奖励
]]

local KingRoadRewardCommand_v2021 = class("KingRoadRewardCommand_v2021", LuaCommandBase)
local KingRoadController_v2021 = require("game.NewUserActivity.KingRoad_v2021.KingRoadController_v2021")

function KingRoadRewardCommand_v2021.create(type, index)
    local ret = KingRoadRewardCommand_v2021.new()
    ret:initWithName("open_server_way.process_reward")

    ret:putParam("type", CCInteger:create(type))
    ret:putParam("index", CCInteger:create(index))
    ret.m_type = type
    ret.m_index = index

    return ret
end

function KingRoadRewardCommand_v2021:handleReceive(dict)
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    KingRoadController_v2021.getInstance():updateAfterReward(self.m_type, params)

    local rwdArr = luaToArray(params.rewardArr)
    PortActController:call("flyReward", rwdArr, false)
    local rwdInfo = RewardController:call("retReward", rwdArr)
    CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    return true
end

return KingRoadRewardCommand_v2021