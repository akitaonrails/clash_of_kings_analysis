--[[
    EpochInfoCommand

    纪元信息命令: era.data
    params:
        无
    return:
        (String) cur_id 当前纪元id
        ISFSArray list 纪元列表
            ISFSObject
                (String) id 纪元
                (int) reward_status 领奖状态：0不能领奖 1可以领奖 2已领奖
                (long) need_task 任务上限
                (long) cur_task 任务当前完成度
                (long) param 任务目标
                (long) need_score 需要的活跃积分
                (long) cur_score 当前已获得的活跃积分
                (int) need_days 进入下一个纪元，需要的天数
                (int) cur_days 已完成的天数
]]

local EpochInfoCommand = class("EpochInfoCommand", LuaCommandBase)

function EpochInfoCommand.create()
    local cmd = EpochInfoCommand.new()
    cmd:initWithName("era.data")
	return cmd
end

function EpochInfoCommand:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    require("game.Epoch.EpochController").getInstance():updateAllEpochInfo(params)
	return true
end

return EpochInfoCommand