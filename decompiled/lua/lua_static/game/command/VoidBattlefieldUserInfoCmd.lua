-- 战场部队信息（个人）
local VoidBattlefieldUserInfoCmd = class("VoidBattlefieldUserInfoCmd", LuaCommandBase)

function VoidBattlefieldUserInfoCmd.create(type, serverId) 
	local ret = VoidBattlefieldUserInfoCmd.new()
	ret:initWithName("vacant.userinfo")
	ret:putParam("type", CCInteger:create(tonumber(type)))
	ret:putParam("serverId", CCInteger:create(tonumber(serverId)))
	return ret
end

function VoidBattlefieldUserInfoCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end

	CCSafeNotificationCenter:postNotification("VoidBattlefieldTroopListView_INIT",params)
	
	return true
end

return VoidBattlefieldUserInfoCmd
