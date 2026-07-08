--[[
    砍价王-放置

    bargain_King.setUpStall
        param:
            pointId int 点id
        返回：
            success	int	放置成功 1
]]

local BargainKingController = require("game.FestivalActivities.BargainKing.BargainKingController")
local BargainKingPutCommand = class("BargainKingPutCommand", LuaCommandBase)

function BargainKingPutCommand.create(pointId, callBack)
    local ret = BargainKingPutCommand.new()
    ret:initWithName("bargain_King.setUpStall")
    ret:putParam("pointId", CCInteger:create(pointId))
    ret.callBack = callBack
    return ret
end

function BargainKingPutCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    local pointId = tbl["infoDic"]["pointId"]
    if pointId then
        CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE_SINGLE", CCInteger:create(pointId))
        if self.callBack then
            self.callBack(pointId)
        end
    end

    return true
end

return BargainKingPutCommand