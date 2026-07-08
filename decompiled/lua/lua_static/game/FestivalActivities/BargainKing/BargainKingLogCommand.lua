--[[
    砍价王-我的砍价记录
    bargain_King.ownBargainLog
        param:
            
        返回：
            bargainLogs Array   砍价记录
                name            String  被砍摊位摊主姓名
                bargain         Int     砍价
                bargainTime     Long    砍价时间
                isBargainKing   boolean 是否是砍价王 true false
]]

local BargainKingController = require("game.FestivalActivities.BargainKing.BargainKingController")
local BargainKingLogCommand = class("BargainKingLogCommand", LuaCommandBase)

function BargainKingLogCommand.create()
    local ret = BargainKingLogCommand.new()
    ret:initWithName("bargain_King.ownBargainLog")
    return ret
end

function BargainKingLogCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    CCSafeNotificationCenter:call("postNotification", "BargainKingLogView:updateView", dict)

    return true
end

return BargainKingLogCommand