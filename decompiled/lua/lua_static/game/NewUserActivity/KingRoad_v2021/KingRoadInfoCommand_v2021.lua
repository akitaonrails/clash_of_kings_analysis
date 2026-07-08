--[[
    王者之路2021 - 获取里程碑列表
        协议名：
        返回：
            type  (int) 类型，0=王者之路，1=进阶之路
            milestoneList (Array) 里程碑列表
                index (int) 里程碑index
                rewardId (Sting)  奖励id
                status   (long)   里程碑状态，0-未达到领奖条件，1-达到条件能领奖，2-已领取奖励
                taskList (Array)  任务列表
                    id (String)      任务的配置id
                    type             任务类型
                    process (long)       已完成的数量
                    targetNum (long) 完成任务所需目标值
]]

local KingRoadInfoCommand_v2021 = class("KingRoadInfoCommand_v2021", LuaCommandBase)
local KingRoadController_v2021 = require("game.NewUserActivity.KingRoad_v2021.KingRoadController_v2021")


function KingRoadInfoCommand_v2021.create()
    local ret = KingRoadInfoCommand_v2021.new()
    ret:initWithName("open_server_way.ui")

    return ret
end

function KingRoadInfoCommand_v2021:handleReceive(dict)
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    KingRoadController_v2021.getInstance():updateViewData(params)

    return true
end

return KingRoadInfoCommand_v2021