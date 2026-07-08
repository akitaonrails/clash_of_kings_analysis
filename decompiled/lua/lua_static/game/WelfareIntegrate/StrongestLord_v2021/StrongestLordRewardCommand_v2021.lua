--[[
    StrongestLordRewardCommand_v2021
    
    最强领主-领取奖励 协议： scoreNew.reward
        传入    
            type            活动类型 1普通活动 2进阶活动
            idx             索引的奖励，是策划配置的积分
        
        返回数据
            rewardArr       通用的奖励格式
            rws             积分进度状态SFSArray
                            idx         索引的奖励，是策划配置的积分
                            reward       奖励状态，true表示已经领取
]]

local StrongestLordController_v2021 = require("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordController_v2021")
local StrongestLordRewardCommand_v2021 = class("StrongestLordRewardCommand_v2021", LuaCommandBase)

function StrongestLordRewardCommand_v2021.create(type, idx)
    local cmd = StrongestLordRewardCommand_v2021.new()
    cmd:initWithName("scoreNew.reward")
    cmd:putParam("type", CCInteger:create(atoi(type)))
    cmd:putParam("idx", CCInteger:create(atoi(idx)))
    cmd.m_type = type
	return cmd
end

function StrongestLordRewardCommand_v2021:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    StrongestLordController_v2021.getInstance():updateTaskData(self.m_type, params)
    CCSafeNotificationCenter:postNotification("StrongestLordView_v2021:updateTask")
    
    local rwdArr = luaToArray(params.rewardArr)
    PortActController:call("flyReward", rwdArr, false)
    local rwdInfo = RewardController:call("retReward", rwdArr)
    CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
	return true
end

return StrongestLordRewardCommand_v2021