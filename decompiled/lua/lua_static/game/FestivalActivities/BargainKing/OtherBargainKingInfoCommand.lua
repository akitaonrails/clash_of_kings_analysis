--[[
    砍价王-获取别人摊位数据
    bargain_King.otherStallData
        param:
            stallUid    String    摊主uid
        返回：
            costPrice   int    原价(存在商品才返回)
            minPrice    int    最低价(存在商品才返回)
            nowPrice    int    现价(存在商品才返回)
            pointId     int    摊位点id(存在商品才返回) 0 代表没有放
            showBarginInfoNum   int     展示的砍价记录条数
            bargainInfo Array  摊位的砍价记录
                name            String  砍价人姓名
                bargain         int     砍价
                bargainTime     long    砍价时间
                isBargainKing   boolean 是否是砍价王 true false
            isBargain           boolean 是否砍过价
            remainBargainNum    Int     当前摊位剩余砍价次数
]]

local BargainKingController = require("game.FestivalActivities.BargainKing.BargainKingController")
local OtherBargainKingInfoCommand = class("OtherBargainKingInfoCommand", LuaCommandBase)

function OtherBargainKingInfoCommand.create(stallUid)
    local ret = OtherBargainKingInfoCommand.new()
    ret:initWithName("bargain_King.otherStallData")
    ret:putParam("stallUid", CCString:create(stallUid))
    return ret
end

function OtherBargainKingInfoCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("BargainKingOtherView:updateView", dict)
    return true
end

return OtherBargainKingInfoCommand