--[[
    TiandaoBoxGetViewCmd
    天道宝箱天道宝箱获取数据协议
]]

--[[
    * 天道宝箱获取数据协议
    * @t|godTreasure.getView|活动界面，能买礼包他条件是在canBuyStart、canBuyEnd之间，且isSendingAward是false
        * @r|canBuyStart|long|能买礼包的开始时间，毫秒
        * @r|canBuyEnd|long|能买礼包的结束时间，毫秒
        * @r|isSendingAward|是否在发放奖励过程中
        * ------ 在不能购买的时候，不传以下字段：-------
        * @r|itemNum|int|道具数量
        * @r|payed|boolean|是否已经付费
        * @r|missions|array|任务列表
        *   @r|missionId|String|任务id
        *   @r|needTimes|int|任务需要的次数
        *   @r|status|byre|任务状态，0-初始状态，1-达到条件能领奖，2-已领取奖励
        *   @r|value|int|任务达成条件的次数
]]

--[[
    "TiandaoBoxGetViewCmd dict" = {
        "cmd"    = "godTreasure.getView"
        "params" = {
            "_cok_"       = "466423000128"
            "addingTime"  = "1575466946"
            "canBuyEnd"   = "1575475199000"
            "canBuyStart" = "1575392400000"
            "infoDic" = {
            }
            "itemNum"     = "0"
            "missions" = {
            }
            "payed"       = "0"
        }
    }
]]

local TiandaoBoxController = require("game.WelfareIntegrate.tiandaoBox.TiandaoBoxController")

local TiandaoBoxGetViewCmd = class("TiandaoBoxGetViewCmd", LuaCommandBase)

function TiandaoBoxGetViewCmd.create(params)
    local cmd = TiandaoBoxGetViewCmd.new()
    cmd:initWithName("godTreasure.getView")
	return cmd
end

function TiandaoBoxGetViewCmd:handleReceive( dict )
    -- dump(dictToLuaTable(dict), "TiandaoBoxGetViewCmd dict")
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    TiandaoBoxController.getInstance():updateViewData(params)

	return true
end

return TiandaoBoxGetViewCmd