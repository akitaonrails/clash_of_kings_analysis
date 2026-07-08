--[[
    砍价王-获取数据
    bargain_King.data
        param:
            无
        返回：
            rewardId    String 道具奖励id
            costPrice   int    原价(存在商品才返回)
            minPrice    int    最低价(存在商品才返回)
            nowPrice    int    现价(存在商品才返回)
            pointId     int    摊位点id(存在商品才返回) 0 代表没有放
            showBarginInfoNum   int     展示的砍价记录条数
            bargainInfo Array  我的摊位的砍价记录
                name            String  砍价人姓名
                bargain         int     砍价
                bargainTime     long    砍价时间
                isBargainKing   boolean 是否是砍价王 true false
            allGoods    Array    全部商品信息
                id              String  id
                costPrice       int     原价
                minPrice        int     最低价
                rewardId        String  道具奖励id
            nextReplaceGoodsTime    long    下次换商品时间
            nextPushKingdomTime     long    下次王国求助时间
            remainPushKingdomNum    int     剩余王国求助次数
            nextPushAllianceTime    long    下次联盟求助时间
            remainPushAllianceNum   int     剩余联盟求助次数
            remainBargainNum        Int     当前摊位剩余砍价次数
]]

local BargainKingController = require("game.FestivalActivities.BargainKing.BargainKingController")
local BargainKingInfoCommand = class("BargainKingInfoCommand", LuaCommandBase)

function BargainKingInfoCommand.create()
    local ret = BargainKingInfoCommand.new()
    ret:initWithName("bargain_King.data")
    return ret
end

function BargainKingInfoCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    BargainKingController.getInstance():updateBargainKingInfo(tbl)
    CCSafeNotificationCenter:postNotification("FestivalActivitiesBargainKingNode:updateView")
    return true
end

return BargainKingInfoCommand