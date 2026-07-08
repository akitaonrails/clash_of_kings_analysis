--[[
    砍价王-分享
        bargain_King.share
        param:
            type    int 0 王国 1 联盟
        返回：
            nextPushKingdomTime     long    下次王国求助时间
            remainPushKingdomNum    int     剩余王国求助次数
            nextPushAllianceTime    long    下次联盟求助时间
            remainPushAllianceNum   int     剩余联盟求助次数
]]

local BargainKingController = require("game.FestivalActivities.BargainKing.BargainKingController")
local BargainKingShareCommand = class("BargainKingShareCommand", LuaCommandBase)

function BargainKingShareCommand.create(type, index)
    local ret = BargainKingShareCommand.new()
    ret:initWithName("bargain_King.share")
    ret:putParam("type", CCInteger:create(type))
    ret:putParam("pointId", CCInteger:create(index))
    return ret
end

function BargainKingShareCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    local instance = BargainKingController.getInstance()
    instance:updateBargainKingTime(tbl)
    local pointId = tbl["infoDic"]["pointId"]
    local type = tbl["infoDic"]["type"]
    if pointId and type then
        instance:sendChatMessage(pointId, type)
    end
    return true
end

return BargainKingShareCommand