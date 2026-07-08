--[[
    ChangeFlagCommand

    countryBanner.change
    客户端发送:
        userBanner(String) //国家简称  (玩家选择的国家)
    服务器返回
        freeNum(int) 剩余免费次数 （如果没有免费次数就返回0）
        spendGold(int) 花费的金币 (免费次数用完后花费的金币)
        userBanner(String) //国家简称  (当前显示的国家)
]]

local ChangeFlagCommand = class("ChangeFlagCommand", LuaCommandBase)

function ChangeFlagCommand.create(banner)
    local cmd = ChangeFlagCommand.new()
    cmd:initWithName("countryBanner.change")
    cmd:putParam("userBanner", CCString:create(banner))
	return cmd
end

function ChangeFlagCommand:handleReceive(dict)
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    local paramDict = dict:objectForKey("params")
    CCSafeNotificationCenter:postNotification("ChangeFlagView:updateView", paramDict)
    local banner = params.userBanner or "UN"
    CCSafeNotificationCenter:postNotification("ChangeFlagView:updateFlag", CCString:create(banner))
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("301023"))
	return true
end

return ChangeFlagCommand