--[[
    FreyrShipGetViewCmd
    神器活动-获取数据协议
]]

--[[
    获取任务信息
    命令:imperialCrown.data
    (long) start 活动开始时间
    (long) end 活动结束时间
    (ISFSArray) list 任务列表
        ISFSObject
            (String) id 任务的配置id
            (long) num 已完成的数量
            (long) targetNum 完成任务所需目标值
            (Sting) rewardId 奖励id
            (long) status 任务状态，0-未达到领奖条件，1-达到条件能领奖，2-已领取奖励
]]

local FreyrShipController = require("game.WelfareIntegrate.FreyrShip.FreyrShipController")

local FreyrShipGetViewCmd = class("FreyrShipGetViewCmd", LuaCommandBase)

function FreyrShipGetViewCmd.create(params)
    local cmd = FreyrShipGetViewCmd.new()
    cmd:initWithName("imperialCrown.data")
	return cmd
end

function FreyrShipGetViewCmd:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    FreyrShipController.getInstance():updateViewData(params)

	return true
end

return FreyrShipGetViewCmd