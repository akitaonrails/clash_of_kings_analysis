--[[
    砍价王-购买

    bargain_King.buy
        param:
            
        返回：
            rewardArray     array   商品信息
]]

local BargainKingController = require("game.FestivalActivities.BargainKing.BargainKingController")
local BargainKingBuyCommand = class("BargainKingBuyCommand", LuaCommandBase)

function BargainKingBuyCommand.create()
    local ret = BargainKingBuyCommand.new()
    ret:initWithName("bargain_King.buy")
    return ret
end

function BargainKingBuyCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    BargainKingController.getInstance():updateBargainKingInfo(nil)
    CCSafeNotificationCenter:call("postNotification", "FestivalActivitiesBargainKingNode:updateView")
        
    local rwdArr = luaToArray(tbl.rewardArray)
    PortActController:call("flyReward", rwdArr, false)
    local rwdInfo = RewardController:call("retReward", rwdArr)
    CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    return true
end

return BargainKingBuyCommand