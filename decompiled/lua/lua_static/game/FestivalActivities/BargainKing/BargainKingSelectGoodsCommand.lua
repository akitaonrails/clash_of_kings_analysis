--[[
    砍价王-选择摊位商品
    bargain_King.replaceGoods
        param:
            stallGoodsId    String  摊位商品表id 对应活动页返回的id
        返回：
            replace         int     更换或添加成功 需要重新获取活动页数据
]]

local BargainKingController = require("game.FestivalActivities.BargainKing.BargainKingController")
local BargainKingSelectGoodsCommand = class("BargainKingSelectGoodsCommand", LuaCommandBase)

function BargainKingSelectGoodsCommand.create(stallGoodsId)
    local ret = BargainKingSelectGoodsCommand.new()
    ret:initWithName("bargain_King.replaceGoods")
    ret:putParam("stallGoodsId", CCString:create(stallGoodsId))
    return ret
end

function BargainKingSelectGoodsCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    BargainKingController.getInstance():updateBargainKingInfo(tbl)
    CCSafeNotificationCenter:call("postNotification", "FestivalActivitiesBargainKingNode:updateView")
    return true
end

return BargainKingSelectGoodsCommand