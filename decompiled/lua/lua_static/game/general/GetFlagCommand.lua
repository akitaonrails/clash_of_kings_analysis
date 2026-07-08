--[[
    GetFlagCommand
    打开设置国旗界面

    countryBanner.data
    服务器返回
        freeNum(int) 剩余免费次数 （如果没有免费次数就返回0）
        spendGold(int) 花费的金币 (免费次数用完后花费的金币)
        userBanner(String) //国家简称  (当前显示的国家)
]]

local GetFlagCommand = class("GetFlagCommand", LuaCommandBase)

function GetFlagCommand.create(params)
    local cmd = GetFlagCommand.new()
    cmd:initWithName("countryBanner.data")
	return cmd
end

function GetFlagCommand:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    local paramDict = dict:objectForKey("params")
    CCSafeNotificationCenter:postNotification("ChangeFlagView:updateView", paramDict)

	return true
end

return GetFlagCommand