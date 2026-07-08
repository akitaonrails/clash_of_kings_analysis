--[[
    砍价王-砍价

    bargain_King.bargain
        param:
            stallUid    String  摊主uid
        返回：
            bargainPrice    int     砍得价格
            rewardArray     array   商品信息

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
local BargainKingBargainCommand = class("BargainKingBargainCommand", LuaCommandBase)

function BargainKingBargainCommand.create(stallUid)
    local ret = BargainKingBargainCommand.new()
    ret:initWithName("bargain_King.bargain")
    ret:putParam("stallUid", CCString:create(stallUid))
    return ret
end

function BargainKingBargainCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    -- 52045252=你帮摊主砍掉{0}钻石\n摊主感激涕零，向你丢了一筐礼物！（邮件查收）
    YesNoDialog:call("show", getLang("52045252", tbl.bargainPrice))
    CCSafeNotificationCenter:call("postNotification", "BargainKingOtherView:updateView", dict)
    
    local rwdArr = luaToArray(tbl.rewardArray)
    PortActController:call("flyReward", rwdArr, false)
    local rwdInfo = RewardController:call("retReward", rwdArr)
    CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    return true
end

return BargainKingBargainCommand