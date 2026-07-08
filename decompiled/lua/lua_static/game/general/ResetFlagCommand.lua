--[[
    ResetFlagCommand

    countryBanner.reset
    服务器返回
        userBanner(String) //国家简称  (当前显示的国家)
]]

local ResetFlagCommand = class("ResetFlagCommand", LuaCommandBase)

function ResetFlagCommand.create(params)
    local cmd = ResetFlagCommand.new()
    cmd:initWithName("countryBanner.reset")
	return cmd
end

function ResetFlagCommand:handleReceive( dict )
    local params = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    local banner = params.userBanner or "UN"
    CCSafeNotificationCenter:postNotification("ChangeFlagView:updateFlag", CCString:create(banner))

	return true
end

return ResetFlagCommand