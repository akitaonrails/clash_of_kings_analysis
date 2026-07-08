--[[
    TiandaoBoxGetRewardCmd
    天道宝箱领取任务奖励协议
]]

--[[
    * 天道宝箱领取任务奖励协议
    * @t|godTreasure.fetchMissionAward|领取任务奖励
        * @p|taskId|String|任务id
        * @r|itemNum|int|道具数量
]]

local TiandaoBoxController = require("game.WelfareIntegrate.tiandaoBox.TiandaoBoxController")

local TiandaoBoxGetRewardCmd = class("TiandaoBoxGetRewardCmd", LuaCommandBase)

function TiandaoBoxGetRewardCmd.create(taskId)
    local cmd = TiandaoBoxGetRewardCmd.new()
    cmd:initWithName("godTreasure.fetchMissionAward")

    if taskId then
        cmd:putParam("taskId", CCString:create(taskId))
    end

	return cmd
end

function TiandaoBoxGetRewardCmd:handleReceive( dict )
    -- dump(dictToLuaTable(dict), "TiandaoBoxGetRewardCmd dict")
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    local itemNum = params["itemNum"]
    -- dump(itemNum, "-----itemNum")
    local old_count = TiandaoBoxController.getInstance().m_itemNum
    if itemNum ~= old_count then
        local tbl = {
            {
                type  = "7", -- C++ RewardType.R_GOODS
                value = {
                    count = tostring(itemNum),
                    itemId = TiandaoBoxController.getInstance():getBoxId(),
                    rewardAdd = tostring(itemNum - old_count),
                }
            }
        }
        local rwdArr = luaToArray(tbl)
        PortActController:call("flyReward", rwdArr, false)
        TiandaoBoxController.getInstance():sendGetViewCmd()
    end
	return true
end

return TiandaoBoxGetRewardCmd