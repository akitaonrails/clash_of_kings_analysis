--[[
    FreyrShipGetRewardCmd
    神器活动-领取任务奖励协议
]]

--[[
    获取任务信息
    命令:imperialCrown.reward
        param:
            (String) id 任务的配置id

        return:
            (boolean) isComplete 是否所有的任务全部完成
            (ISFSArray) crown_list 神器列表 isComplete为true的情况下才会下发
            (ISFSArray) crown_effects  isComplete为true的情况下才会下发
            (ISFSArray) reward 领取得到的奖励
]]

local FreyrShipController = require("game.WelfareIntegrate.FreyrShip.FreyrShipController")

local FreyrShipGetRewardCmd = class("FreyrShipGetRewardCmd", LuaCommandBase)

function FreyrShipGetRewardCmd.create(taskId)
    local cmd = FreyrShipGetRewardCmd.new()
    cmd:initWithName("imperialCrown.reward")

    if taskId then
        cmd:putParam("id", CCString:create(taskId))
    end

	return cmd
end

function FreyrShipGetRewardCmd:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    if params.reward then
        FreyrShipController.getInstance():sendGetViewCmd()
        local rwdArr = luaToArray(params.reward)
        PortActController:call("flyReward", rwdArr, false)
        local rwdInfo = RewardController:call("retReward", rwdArr)
        CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    end

    if params.isComplete == "1" then -- 是否所有的任务全部完成
        local CrownManager = require("game.crown.CrownManager")
        CrownManager.crown_list = params.crown_list
        table.sort(CrownManager.crown_list, function (a, b)
            return tonumber(a.crown_id) < tonumber(b.crown_id)
        end)
        CrownManager.updateEffects(params.crown_effects)

        local view = Drequire("game.WelfareIntegrate.FreyrShip.FreyrShipGetCrownView"):create()
        PopupViewController:addPopupView(view)
    end

	return true
end

return FreyrShipGetRewardCmd