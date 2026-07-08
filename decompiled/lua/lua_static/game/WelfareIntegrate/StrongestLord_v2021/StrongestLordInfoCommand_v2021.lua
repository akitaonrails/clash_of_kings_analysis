--[[
    StrongestLordInfoCommand_v2021
    
    获取最强领主界面数据 协议： scoreNew.data
        传入
            type            活动类型 1普通活动 2进阶活动

        返回数据
            score       积分
            type        活动类型 1普通活动 2进阶活动
            stTime      表示开始时间
            preTime     表示准备时间
            endTime     结束时间，毫秒值
            actId       活动id
            rank        我的排行 -1表示没有上排行榜
            rws             积分进度状态SFSArray
                            idx         索引的奖励，是策划配置的积分
                            reward       奖励状态，true表示已经领取
            events      任务列表（只含类型）
]]
local StrongestLordController_v2021 = require("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordController_v2021")
local StrongestLordInfoCommand_v2021 = class("StrongestLordInfoCommand_v2021", LuaCommandBase)

function StrongestLordInfoCommand_v2021.create(type)
    local cmd = StrongestLordInfoCommand_v2021.new()
    cmd:initWithName("scoreNew.data")
    cmd:putParam("type", CCInteger:create(atoi(type)))
	return cmd
end

function StrongestLordInfoCommand_v2021:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    StrongestLordController_v2021.getInstance():updateData(params)
    CCSafeNotificationCenter:postNotification("StrongestLordView_v2021:updateView")
	return true
end

return StrongestLordInfoCommand_v2021